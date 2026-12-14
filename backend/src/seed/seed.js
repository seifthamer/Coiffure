const bcrypt = require('bcryptjs');
const { SERVICE_CATEGORIES } = require('../constants/serviceCategories');
const mongoose = require('mongoose');
const env = require('../config/env');
const { connectDb } = require('../config/db');
const Availability = require('../models/Availability');
const Location = require('../models/Location');
const Service = require('../models/Service');
const User = require('../models/User');

const DEMO_BARBER_EMAIL = 'barber@superbarber.tn';

const BCRYPT_COST = 12;

function openingHours() {
  return [0, 1, 2, 3, 4, 5, 6].map((day) => ({
    day,
    open: '09:00',
    close: '20:00',
    closed: day === 0,
  }));
}

const SALON = {
  name: 'Super Barber',
  address: 'Avenue Habib Bourguiba',
  city: 'Tunis',
  phone: '+21671100001',
  whatsapp: '+21671100001',
  mapLink: 'https://maps.google.com/?q=Avenue+Habib+Bourguiba+Tunis',
  facebook: 'superbarber.tunis',
  instagram: 'superbarber.tunis',
};

function offer(fr, ar, en, category, price, durationMin) {
  return { name: { fr, ar, en }, category, price, durationMin };
}

const SERVICES = [
  offer('Coupe femme', 'قصة نسائية', 'Women\'s Haircut', 'haircuts', 35, 45),
  offer('Pointes', 'تقليم الأطراف', 'Hair Trimming', 'haircuts', 18, 20),
  offer('Coupe courte', 'قصة قصيرة', 'Short Haircut', 'haircuts', 30, 40),
  offer('Coupe longue', 'قصة طويلة', 'Long Haircut', 'haircuts', 40, 60),
  offer('Coupe dégradée', 'قصة متدرجة', 'Layered Haircut', 'haircuts', 45, 60),
  offer('Frange', 'غرة', 'Bangs Haircut', 'haircuts', 15, 20),

  offer('Brushing', 'سشوار', 'Blow-Dry', 'styling', 25, 40),
  offer('Lissage', 'فرد الشعر', 'Hair Straightening', 'styling', 30, 45),
  offer('Boucles', 'تجعيد الشعر', 'Hair Curling', 'styling', 30, 45),
  offer('Ondulations', 'تسريحة مموجة', 'Wavy Hairstyle', 'styling', 35, 50),
  offer('Tresses', 'ضفائر', 'Braids', 'styling', 40, 60),
  offer('Queue de cheval', 'ذيل الحصان', 'Ponytail', 'styling', 20, 30),
  offer('Coiffure de soirée', 'تسريحة سهرة', 'Evening Hairstyle', 'styling', 55, 60),
  offer('Coiffure de mariage', 'تسريحة زفاف', 'Wedding Hairstyle', 'styling', 90, 90),

  offer('Coloration complète', 'صبغ كامل', 'Full Hair Coloring', 'color', 80, 120),
  offer('Coloration des racines', 'صبغ الجذور', 'Root Coloring', 'color', 45, 60),
  offer('Mèches', 'خصلات', 'Highlights', 'color', 90, 120),
  offer('Balayage', 'بالياج', 'Balayage', 'color', 130, 150),
  offer('Ombré', 'أومبري', 'Ombre Hair', 'color', 110, 150),
  offer('Correction de couleur', 'تصحيح اللون', 'Color Correction', 'color', 160, 180),
  offer('Décoloration', 'تشقير', 'Hair Bleaching', 'color', 100, 120),

  offer('Lissage kératine', 'كيراتين', 'Keratin Treatment', 'treatments', 180, 150),
  offer('Soin protéiné', 'علاج بروتين', 'Protein Treatment', 'treatments', 70, 60),
  offer('Botox capillaire', 'بوتوكس الشعر', 'Hair Botox', 'treatments', 160, 120),
  offer('Hydratation capillaire', 'ترطيب الشعر', 'Hair Hydration', 'treatments', 45, 45),
  offer('Masque capillaire', 'ماسك الشعر', 'Hair Mask', 'treatments', 35, 30),
  offer('Soin réparateur', 'علاج ترميم', 'Hair Repair Treatment', 'treatments', 55, 45),
  offer('Spa capillaire', 'سبا الشعر', 'Hair Spa', 'treatments', 75, 60),

  offer('Manucure', 'مانيكير', 'Manicure', 'nails', 25, 40),
  offer('Pédicure', 'باديكير', 'Pedicure', 'nails', 35, 50),
  offer('Ongles en gel', 'أظافر جل', 'Gel Nails', 'nails', 50, 60),
  offer('Nail art', 'رسم الأظافر', 'Nail Art', 'nails', 25, 30),
  offer('French manucure', 'مانيكير فرنسي', 'French Manicure', 'nails', 35, 45),
  offer('Extensions d\'ongles', 'تركيب أظافر', 'Nail Extensions', 'nails', 70, 90),

  offer('Nettoyage de peau', 'تنظيف البشرة', 'Facial Cleansing', 'facial', 40, 45),
  offer('Nettoyage profond', 'تنظيف عميق', 'Deep Facial Cleaning', 'facial', 60, 60),
  offer('Soin hydratant visage', 'ترطيب الوجه', 'Hydrating Facial', 'facial', 55, 60),
  offer('Masque visage', 'ماسك الوجه', 'Face Mask', 'facial', 30, 30),
  offer('Gommage visage', 'تقشير البشرة', 'Skin Exfoliation', 'facial', 45, 40),

  offer('Épilation sourcils', 'تشكيل الحواجب', 'Eyebrow Shaping', 'brows', 15, 20),
  offer('Teinture sourcils', 'صبغ الحواجب', 'Eyebrow Tinting', 'brows', 20, 20),
  offer('Extensions de cils', 'تركيب الرموش', 'Eyelash Extensions', 'brows', 90, 120),
  offer('Rehaussement de cils', 'رفع الرموش', 'Lash Lift', 'brows', 55, 60),
  offer('Teinture de cils', 'صبغ الرموش', 'Eyelash Tinting', 'brows', 20, 20),
  offer('Lamination des sourcils', 'تصفيح الحواجب', 'Brow Lamination', 'brows', 45, 45),

  offer('Maquillage naturel', 'مكياج طبيعي', 'Natural Makeup', 'makeup', 40, 40),
  offer('Maquillage de soirée', 'مكياج سهرة', 'Evening Makeup', 'makeup', 65, 50),
  offer('Maquillage mariée', 'مكياج العروس', 'Bridal Makeup', 'makeup', 140, 90),
  offer('Maquillage de fête', 'مكياج حفلة', 'Party Makeup', 'makeup', 55, 45),

  offer('Jambes complètes', 'الساقين كاملتين', 'Full Legs', 'waxing', 35, 40),
  offer('Demi-jambes', 'نصف الساق', 'Half Legs', 'waxing', 20, 25),
  offer('Bras', 'الذراعين', 'Arms', 'waxing', 20, 25),
  offer('Aisselles', 'الإبطين', 'Underarms', 'waxing', 12, 15),
  offer('Visage', 'الوجه', 'Face', 'waxing', 15, 15),
  offer('Maillot', 'البكيني', 'Bikini', 'waxing', 25, 20),

  offer('Massage du crâne', 'تدليك الرأس', 'Head Massage', 'spa', 25, 30),
  offer('Massage relaxant', 'تدليك استرخاء', 'Relaxing Massage', 'spa', 55, 60),
  offer('Massage du corps', 'تدليك الجسم', 'Body Massage', 'spa', 75, 60),
  offer('Spa cheveux', 'سبا الشعر والاسترخاء', 'Hair Spa Ritual', 'spa', 65, 45),
  offer('Hammam', 'حمام مغربي', 'Hammam', 'spa', 45, 45),

  offer('Coiffure mariée', 'تسريحة العروس', 'Bridal Hairstyle', 'bridal', 120, 90),
  offer('Maquillage de la mariée', 'مكياج العروس الكامل', 'Bridal Makeup Service', 'bridal', 160, 90),
  offer('Soin cheveux mariée', 'علاج شعر العروس', 'Bridal Hair Treatment', 'bridal', 80, 60),
  offer('Forfait mariage complet', 'باقة العروس الكاملة', 'Complete Bridal Package', 'bridal', 450, 240),
];

async function insertOnce(model, filter, payload) {
  const existing = await model.findOne(filter);
  if (existing) return { doc: existing, created: 0 };
  try {
    const doc = await model.create(payload);
    return { doc, created: 1 };
  } catch (err) {
    if (err && err.code === 11000) {
      const doc = await model.findOne(filter);
      if (doc) return { doc, created: 0 };
    }
    throw err;
  }
}

async function seedLocations() {
  const hours = openingHours();
  let created = 0;
  let doc = await Location.findOne({ name: SALON.name });
  if (!doc) {
    doc = await Location.findOne({ name: 'Super Barber — Location 1' });
    if (doc) {
      doc.name = SALON.name;
      doc.address = SALON.address;
      doc.city = SALON.city;
      doc.phone = SALON.phone;
      doc.whatsapp = SALON.whatsapp;
      doc.mapLink = SALON.mapLink;
      doc.facebook = SALON.facebook;
      doc.instagram = SALON.instagram;
      doc.isActive = true;
      await doc.save();
    } else {
      doc = await Location.create({ ...SALON, openingHours: hours, isActive: true });
      created = 1;
    }
  } else {
    const samePlace = doc.address === SALON.address && doc.city === SALON.city;
    let changed = !doc.isActive;
    doc.isActive = true;
    if (samePlace) {
      for (const key of ['whatsapp', 'mapLink', 'facebook', 'instagram']) {
        if (!doc[key]) {
          doc[key] = SALON[key];
          changed = true;
        }
      }
    } else {
      if (!doc.whatsapp && doc.phone) {
        doc.whatsapp = doc.phone;
        changed = true;
      }
      if (!doc.mapLink) {
        const query = encodeURIComponent(`${doc.address} ${doc.city}`.trim());
        doc.mapLink = `https://maps.google.com/?q=${query}`;
        changed = true;
      }
    }
    if (changed) await doc.save();
  }
  await Location.updateMany(
    { _id: { $ne: doc._id }, isActive: true },
    { $set: { isActive: false } },
  );
  return { docs: [doc], created };
}

async function seedServices() {
  let created = 0;
  for (const service of SERVICES) {
    const result = await insertOnce(Service, { 'name.fr': service.name.fr }, {
      ...service,
      isActive: true,
    });
    created += result.created;
  }
  await Service.updateMany(
    { category: { $nin: SERVICE_CATEGORIES } },
    { $set: { isActive: false } },
  );
  return { created };
}

async function seedAdmin() {
  const password = process.env.ADMIN_PASSWORD || '';
  if (password.length < 8 || password.length > 72) {
    throw new Error('Set ADMIN_PASSWORD in backend/.env (8 to 72 characters) before seeding.');
  }

  const email = env.adminEmail;
  const existing = await User.findOne({ email });
  if (existing) {
    if (existing.role !== 'admin' || existing.status !== 'active') {
      existing.role = 'admin';
      existing.status = 'active';
      await existing.save();
    }
    return { created: 0, email };
  }

  const passwordHash = await bcrypt.hash(password, BCRYPT_COST);
  try {
    await User.create({
      fullName: process.env.ADMIN_NAME || 'Super Barber Admin',
      email,
      phone: process.env.ADMIN_PHONE || '+21620000000',
      passwordHash,
      role: 'admin',
      status: 'active',
      locationIds: [],
    });
  } catch (err) {
    if (err && err.code === 11000) return { created: 0, email };
    throw err;
  }
  return { created: 1, email };
}

async function seedDemoBarber(locations) {
  const location = locations[0];
  if (!location) return { created: false, reason: 'no-location' };

  const existing = await User.findOne({ email: DEMO_BARBER_EMAIL });
  if (existing && existing.status !== 'active') {
    return { created: false, email: DEMO_BARBER_EMAIL, reason: 'exists-not-active' };
  }

  let user = existing;
  let created = false;
  if (!user) {
    const password = process.env.DEMO_BARBER_PASSWORD || 'Barber_2026';
    user = await User.create({
      fullName: 'Yassine Trabelsi',
      email: DEMO_BARBER_EMAIL,
      phone: '+21655000001',
      passwordHash: await bcrypt.hash(password, BCRYPT_COST),
      role: 'employee',
      status: 'active',
      locationIds: [location._id],
    });
    created = true;
  } else {
    const onlyThisSalon = user.locationIds.length === 1
      && String(user.locationIds[0]) === String(location._id);
    if (!onlyThisSalon) {
      user.locationIds = [location._id];
      await user.save();
    }
  }

  const availabilityCount = await Availability.countDocuments({ employeeId: user._id });
  if (availabilityCount === 0) {
    const ranges = [
      { start: '09:00', end: '13:00' },
      { start: '14:00', end: '19:00' },
    ];
    await Availability.insertMany(
      [1, 2, 3, 4, 5, 6].map((weekday) => ({
        employeeId: user._id,
        locationId: location._id,
        weekday,
        ranges,
        slotStepMin: 15,
      })),
    );
  }

  return {
    created,
    email: DEMO_BARBER_EMAIL,
    locationId: String(location._id),
  };
}

async function seed() {
  const locations = await seedLocations();
  const services = await seedServices();
  const admin = await seedAdmin();
  await seedDemoBarber(locations.docs);
  console.log(`locations created: ${locations.created}`);
  console.log(`services created: ${services.created}`);
  console.log(`admin: ${admin.email}`);
}

async function main() {
  await connectDb();
  try {
    await seed();
  } finally {
    await mongoose.disconnect();
  }
}

main().catch((err) => {
  console.error(err.message || err);
  process.exit(1);
});
