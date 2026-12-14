const { execFileSync, spawn } = require('child_process');
const fs = require('fs');
const net = require('net');
const path = require('path');
const dotenv = require('dotenv');

const root = path.resolve(__dirname, '..');
dotenv.config({ path: path.join(root, '.env') });

const port = Number(process.env.PORT) || 4000;
const publicUrl = String(
  process.env.NGROK_URL || 'https://dares-pacify-importer.ngrok-free.dev',
).trim();

function wingetNgrok() {
  const packages = process.env.LOCALAPPDATA
    && path.join(process.env.LOCALAPPDATA, 'Microsoft', 'WinGet', 'Packages');
  if (!packages || !fs.existsSync(packages)) return null;
  const dirs = fs.readdirSync(packages, { withFileTypes: true })
    .filter((entry) => entry.isDirectory() && entry.name.toLowerCase().startsWith('ngrok.ngrok'));
  for (const dir of dirs) {
    const candidate = path.join(packages, dir.name, 'ngrok.exe');
    if (fs.existsSync(candidate)) return candidate;
  }
  return null;
}

function ngrokBinary() {
  const fromEnv = String(process.env.NGROK_BIN || '').trim();
  const candidates = [
    fromEnv,
    process.env.LOCALAPPDATA && path.join(process.env.LOCALAPPDATA, 'ngrok', 'ngrok.exe'),
    wingetNgrok(),
  ].filter(Boolean);
  return candidates.find((candidate) => fs.existsSync(candidate)) || 'ngrok';
}

function ngrokVersion(binary) {
  try {
    const output = execFileSync(binary, ['version'], { encoding: 'utf8' });
    const match = String(output).match(/(\d+)\.(\d+)\.(\d+)/);
    return match ? match.slice(1, 4).map(Number) : null;
  } catch {
    return null;
  }
}

function versionAtLeast(version, minimum) {
  for (let index = 0; index < 3; index += 1) {
    const left = version[index] || 0;
    const right = minimum[index] || 0;
    if (left !== right) return left > right;
  }
  return true;
}

function killTree(child) {
  if (!child || child.exitCode !== null) return;
  if (process.platform === 'win32') {
    spawn('taskkill', ['/pid', String(child.pid), '/t', '/f'], {
      stdio: 'ignore',
      windowsHide: true,
    });
    return;
  }
  child.kill('SIGTERM');
}

function portOpen(targetPort) {
  return new Promise((resolve) => {
    const socket = net.connect({ port: targetPort, host: '127.0.0.1' });
    const finish = (open) => {
      socket.removeAllListeners();
      socket.destroy();
      resolve(open);
    };
    socket.once('connect', () => finish(true));
    socket.once('error', () => finish(false));
  });
}

async function tunnelAlreadyUp() {
  try {
    const response = await fetch('http://127.0.0.1:4040/api/tunnels');
    if (!response.ok) return false;
    const body = await response.json();
    const tunnels = Array.isArray(body.tunnels) ? body.tunnels : [];
    return tunnels.some((tunnel) => tunnel.public_url === publicUrl);
  } catch {
    return false;
  }
}

function startApi() {
  const nodemon = path.join(root, 'node_modules', 'nodemon', 'bin', 'nodemon.js');
  return spawn(process.execPath, [nodemon, 'src/server.js'], {
    cwd: root,
    stdio: 'inherit',
  });
}

function startTunnel() {
  return spawn(ngrokBinary(), [
    'http',
    String(port),
    '--url',
    publicUrl,
    '--log=stdout',
  ], {
    cwd: root,
    stdio: 'inherit',
  });
}

async function main() {
  const apiUp = await portOpen(port);
  const tunnelUp = await tunnelAlreadyUp();

  console.log(`Public URL: ${publicUrl}`);

  if (!tunnelUp) {
    const binary = ngrokBinary();
    const version = ngrokVersion(binary);
    if (!version) {
      console.error('ngrok was not found. Windows Defender removed the updated program.');
      console.error('Open Windows Security, then Virus & threat protection, then Protection history, and choose Allow on the ngrok file.');
      process.exit(1);
    }
    if (!versionAtLeast(version, [3, 31, 0])) {
      console.error(`ngrok ${version.join('.')} is too old. This account requires 3.31.0 or newer.`);
      console.error('Windows Defender removed the updated ngrok. Open Windows Security, then Virus & threat protection, then Protection history, and choose Allow on that file.');
      process.exit(1);
    }
  }

  if (apiUp && tunnelUp) {
    console.log(`API is already on http://localhost:${port} and the tunnel is already up.`);
    return;
  }

  let api = null;
  let tunnel = null;
  let stopping = false;

  function shutdown(code = 0) {
    if (stopping) return;
    stopping = true;
    if (api) killTree(api);
    if (tunnel) killTree(tunnel);
    setTimeout(() => process.exit(code), 300);
  }

  process.on('SIGINT', () => shutdown(0));
  process.on('SIGTERM', () => shutdown(0));

  if (apiUp) {
    console.log(`API is already on http://localhost:${port}`);
  } else {
    console.log(`Starting API on http://localhost:${port}`);
    api = startApi();
    api.on('exit', (code) => {
      if (!stopping) shutdown(code ?? 0);
    });
  }

  if (tunnelUp) {
    console.log('Tunnel is already up.');
    if (!api) return;
  } else {
    tunnel = startTunnel();
    tunnel.on('error', (error) => {
      if (stopping) return;
      console.error(error.code === 'ENOENT'
        ? 'ngrok was not found. Restore it from Windows Security, Protection history.'
        : error.message);
      shutdown(1);
    });
    tunnel.on('exit', (code) => {
      if (stopping) return;
      console.error(`ngrok exited (${code ?? 0}).`);
      if (api) shutdown(code ?? 1);
    });
  }
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
