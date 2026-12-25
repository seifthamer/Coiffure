const { AppError } = require('../utils/errors');
const { ok } = require('../utils/http');
const admin = require('../services/adminService');
const { commitPhoto, removeStoredPhoto } = require('../middleware/servicePhoto');

async function employees(req, res) {
  res.json(ok({ employees: await admin.listEmployees(req.validated.query.status) }));
}

async function createEmployee(req, res) {
  const employee = await admin.createEmployee(req.validated.body);
  res.status(201).json(ok({ employee }));
}

async function employee(req, res) {
  res.json(ok(await admin.employeeDetail(req.validated.params.id)));
}

async function updateEmployee(req, res) {
  const employee = await admin.updateEmployee(req.validated.params.id, req.validated.body);
  res.json(ok({ employee }));
}

async function removeEmployee(req, res) {
  await admin.deleteEmployee(req.validated.params.id);
  res.json(ok({ deleted: true }));
}

async function clients(req, res) {
  res.json(ok({ clients: await admin.listClients() }));
}

async function createClient(req, res) {
  const client = await admin.createClient(req.validated.body);
  res.status(201).json(ok({ client }));
}

async function updateClient(req, res) {
  const client = await admin.updateClient(req.validated.params.id, req.validated.body);
  res.json(ok({ client }));
}

async function removeClient(req, res) {
  await admin.deleteClient(req.validated.params.id);
  res.json(ok({ deleted: true }));
}

async function locations(req, res) {
  res.json(ok({ locations: await admin.listLocations() }));
}

async function location(req, res) {
  const rows = await admin.listLocations();
  const found = rows.find((item) => item.id === req.validated.params.id);
  if (!found) throw new AppError(404, 'NOT_FOUND', 'Location not found');
  res.json(ok({ location: found }));
}

async function updateLocation(req, res) {
  const location = await admin.updateLocation(req.validated.params.id, req.validated.body);
  res.json(ok({ location }));
}

async function services(req, res) {
  res.json(ok({
    services: await admin.listServices(),
    hiddenCategories: await admin.hiddenCategories(),
  }));
}

async function createService(req, res) {
  const service = await admin.createService(req.validated.body);
  res.status(201).json(ok({ service }));
}

async function updateService(req, res) {
  const service = await admin.updateService(req.validated.params.id, req.validated.body);
  res.json(ok({ service }));
}

async function deleteService(req, res) {
  await admin.deleteService(req.validated.params.id);
  res.json(ok({ deleted: true }));
}

async function uploadServicePhoto(req, res) {
  if (!req.file) throw new AppError(400, 'VALIDATION_ERROR', 'Photo required');
  const image = commitPhoto(req.file);
  try {
    const service = await admin.setServicePhoto(req.validated.params.id, image);
    res.json(ok({ service }));
  } catch (error) {
    removeStoredPhoto(image);
    throw error;
  }
}

async function deleteCategory(req, res) {
  await admin.deleteCategory(req.validated.params.category);
  res.json(ok({ deleted: true }));
}

async function bookings(req, res) {
  res.json(ok({ bookings: await admin.adminBookings(req.validated.query) }));
}

async function createBooking(req, res) {
  const booking = await admin.adminCreateBooking(req.validated.body);
  res.status(201).json(ok({ booking }));
}

async function updateBooking(req, res) {
  const booking = await admin.adminUpdateBooking(req.validated.params.id, req.validated.body);
  res.json(ok({ booking }));
}

async function stats(req, res) {
  res.json(ok({ stats: await admin.stats(req.validated.query) }));
}

async function wallet(req, res) {
  res.json(ok({ wallet: await admin.wallet(req.validated.query) }));
}

module.exports = {
  employees,
  createEmployee,
  employee,
  clients,
  createClient,
  updateClient,
  removeClient,
  updateEmployee,
  removeEmployee,
  locations,
  location,
  updateLocation,
  services,
  createService,
  updateService,
  deleteService,
  uploadServicePhoto,
  deleteCategory,
  bookings,
  createBooking,
  updateBooking,
  stats,
  wallet,
};
