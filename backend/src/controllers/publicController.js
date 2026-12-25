const Location = require('../models/Location');
const Service = require('../models/Service');
const User = require('../models/User');
const { AppError } = require('../utils/errors');
const { ok } = require('../utils/http');
const { generateSlots } = require('../services/slotService');
const {
  cancelPublicBooking,
  createPublicBooking,
  lookupPublicBooking,
} = require('../services/bookingService');
const { photoFile } = require('../middleware/servicePhoto');
const { avatarFile } = require('../middleware/avatarUpload');

function toPublicLocation(location) {
  return {
    id: String(location._id),
    name: location.name,
    address: location.address,
    city: location.city,
    phone: location.phone,
    whatsapp: location.whatsapp || '',
    mapLink: location.mapLink || '',
    facebook: location.facebook || '',
    instagram: location.instagram || '',
    tiktok: location.tiktok || '',
    openingHours: (location.openingHours || []).map((hour) => ({
      day: hour.day,
      open: hour.open,
      close: hour.close,
      closed: hour.closed,
    })),
    isActive: location.isActive,
  };
}

async function listLocations(req, res) {
  const locations = await Location.find({ isActive: true }).sort({ name: 1 });
  res.json(ok({ locations: locations.map(toPublicLocation) }));
}

async function listServices(req, res) {
  const services = await Service.find({ isActive: true }).sort({ category: 1, 'name.fr': 1 });
  res.json(ok({
    services: services.map((service) => ({
      id: String(service._id),
      name: {
        fr: service.name.fr,
        ar: service.name.ar,
        en: service.name.en,
      },
      description: {
        fr: service.description?.fr || '',
        ar: service.description?.ar || '',
        en: service.description?.en || '',
      },
      category: service.category,
      section: service.section || '',
      sortOrder: service.sortOrder || 0,
      price: service.price,
      priceFrom: Boolean(service.priceFrom),
      unit: service.unit || '',
      image: service.image || '',
      durationMin: service.durationMin,
      isActive: service.isActive,
    })),
  }));
}

async function listEmployees(req, res) {
  const { id } = req.validated.params;
  const location = await Location.findOne({ _id: id, isActive: true }).select('_id');
  if (!location) throw new AppError(404, 'NOT_FOUND', 'Location not found');
  const employees = await User.find({
    role: 'employee',
    status: 'active',
    locationIds: id,
  })
    .sort({ fullName: 1 })
    .select('fullName avatarUrl');
  res.json(ok({
    employees: employees.map((employee) => ({
      id: String(employee._id),
      fullName: employee.fullName,
      avatarUrl: employee.avatarUrl || null,
    })),
  }));
}

async function listSlots(req, res) {
  const slots = await generateSlots(req.validated.query);
  res.json(ok({ slots }));
}

async function createBooking(req, res) {
  const booking = await createPublicBooking(req.validated.body, req.user);
  res.status(201).json(ok({ booking }));
}

async function lookupBooking(req, res) {
  const { code, phone } = req.validated.query;
  const booking = await lookupPublicBooking(code, phone);
  res.json(ok({ booking }));
}

function avatar(req, res) {
  const file = avatarFile(req.validated.params.name);
  if (!file) throw new AppError(404, 'NOT_FOUND', 'Photo not found');
  res.set('Cache-Control', 'public, max-age=86400');
  res.type('image/jpeg');
  res.sendFile(file);
}

function servicePhoto(req, res) {
  const file = photoFile(req.validated.params.name);
  if (!file) throw new AppError(404, 'NOT_FOUND', 'Photo not found');
  res.set('Cache-Control', 'public, max-age=86400');
  res.type('image/jpeg');
  res.sendFile(file);
}

async function cancelBooking(req, res) {
  const booking = await cancelPublicBooking(req.validated.params.code, req.validated.body.phone);
  res.json(ok({ booking }));
}

module.exports = {
  listLocations,
  listServices,
  listEmployees,
  listSlots,
  createBooking,
  lookupBooking,
  servicePhoto,
  avatar,
  cancelBooking,
};
