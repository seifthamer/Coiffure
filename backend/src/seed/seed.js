const bcrypt = require('bcryptjs');
const { SERVICE_CATEGORIES } = require('../constants/serviceCategories');
const mongoose = require('mongoose');
const env = require('../config/env');
const { connectDb } = require('../config/db');
const Availability = require('../models/Availability');
const Location = require('../models/Location');
const Catalog = require('../models/Catalog');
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
  tiktok: 'https://www.tiktok.com/@halimbeautycenter?_r=1&_t=ZS-9CHbyig3OXl',
};

function offer(fr, ar, en, category, price, durationMin) {
  return { name: { fr, ar, en }, category, price, durationMin };
}

const permanentImages = {
  Nez: 'pierce_nose.jpg',
  Nombril: 'pierce_navel.jpg',
  Sourcil: 'pierce_brow.jpg',
  Oreille: 'pierce_ear.jpg',
  'Lèvre': 'pierce_lip.jpg',
  'Zone piercing': 'pierce_zone.jpg',
  Langue: 'pierce_tongue.jpg',
  'Taches de rousseur': 'pierce_freckles.jpg',
  'Grain de beauté': 'pierce_beauty_mark.jpg',
  'Tatouage sourcils': 'pmu_brow_tattoo.jpg',
  Microblading: 'pmu_microblading.jpg',
  Microshading: 'pmu_microshading.jpg',
  'BB Lips': 'pmu_bb_lips.jpg',
  'Contour des lèvres': 'pmu_lip_contour.jpg',
  Eyeliner: 'pmu_eyeliner.jpg',
  'Correction microshading': 'pmu_microshading_fix.jpg',
  'Correction micro et tatouage': 'pmu_correction.jpg',
};

function menu(fr, ar, en, section, price, durationMin, sortOrder, dFr, dAr, dEn) {
  return {
    name: { fr, ar, en },
    category: 'permanent',
    section,
    sortOrder,
    price,
    durationMin,
    description: { fr: dFr, ar: dAr, en: dEn },
    image: permanentImages[fr] || '',
  };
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

  menu('Nez', 'ثقب الأنف', 'Nose', 'piercing', 50, 20, 1,
    'Bijou posé sur une narine.',
    'زينة توضع على فتحة أنف واحدة.',
    'Jewelry placed on one nostril.'),
  menu('Nombril', 'ثقب السرة', 'Navel', 'piercing', 80, 30, 2,
    'Piercing du nombril avec un bijou.',
    'ثقب السرة مع وضع الزينة.',
    'Navel piercing with jewelry.'),
  menu('Sourcil', 'ثقب الحاجب', 'Eyebrow', 'piercing', 80, 20, 3,
    'Piercing du sourcil.',
    'ثقب الحاجب مع وضع الزينة.',
    'Eyebrow piercing with jewelry.'),
  menu('Oreille', 'ثقب الأذن', 'Ear', 'piercing', 45, 20, 4,
    'Piercing du lobe ou du cartilage.',
    'ثقب شحمة الأذن أو الغضروف.',
    'Lobe or cartilage piercing.'),
  menu('Lèvre', 'ثقب الشفة', 'Lip', 'piercing', 80, 20, 5,
    'Piercing de la lèvre.',
    'ثقب الشفة مع وضع الزينة.',
    'Lip piercing with jewelry.'),
  menu('Zone piercing', 'منطقة الثقب', 'Piercing zone', 'piercing', 200, 45, 6,
    'Plusieurs piercings sur une même zone.',
    'عدة ثقوب في منطقة واحدة.',
    'Several piercings in one area.'),
  menu('Langue', 'ثقب اللسان', 'Tongue', 'piercing', 120, 30, 7,
    'Piercing de la langue.',
    'ثقب اللسان مع وضع الزينة.',
    'Tongue piercing with jewelry.'),
  menu('Taches de rousseur', 'نمش', 'Freckles', 'piercing', 300, 60, 8,
    'Taches de rousseur dessinées en maquillage permanent.',
    'نمش يُرسم بتقنية المكياج الدائم.',
    'Freckles drawn as permanent makeup.'),
  menu('Grain de beauté', 'شامة', 'Beauty mark', 'piercing', 50, 20, 9,
    'Grain de beauté dessiné.',
    'شامة تُرسم على البشرة.',
    'A drawn beauty mark.'),

  menu('Tatouage sourcils', 'تاتو الحواجب', 'Eyebrow Tattoo', 'permanentMakeup', 350, 90, 1,
    'Tatouage des sourcils pour un tracé durable.',
    'تاتو للحواجب برسم يدوم.',
    'A lasting tattooed eyebrow shape.'),
  menu('Microblading', 'مايكروبليدينغ', 'Microblading', 'permanentMakeup', 400, 120, 2,
    'Poils dessinés un à un pour un sourcil naturel.',
    'رسم الشعرات واحدة واحدة لمظهر طبيعي.',
    'Individual strokes for a natural brow.'),
  menu('Microshading', 'مايكروشيدينغ', 'Microshading', 'permanentMakeup', 500, 120, 3,
    'Effet poudré pour des sourcils plus denses.',
    'تأثير بودرة لحواجب أكثف.',
    'A powdered effect for fuller brows.'),
  menu('BB Lips', 'بي بي ليبس', 'BB Lips', 'permanentMakeup', 450, 90, 4,
    'Couleur des lèvres uniformisée, effet nude.',
    'توحيد لون الشفاه بتأثير طبيعي.',
    'Even lip color with a nude effect.'),
  menu('Contour des lèvres', 'تحديد الشفاه', 'Lip Contour', 'permanentMakeup', 250, 60, 5,
    'Contour des lèvres redessiné.',
    'إعادة رسم محيط الشفاه.',
    'The lip line redrawn.'),
  menu('Eyeliner', 'آيلاينر', 'Eyeliner', 'permanentMakeup', 400, 75, 6,
    'Trait d\'eyeliner permanent.',
    'خط آيلاينر دائم.',
    'A permanent eyeliner line.'),
  menu('Correction microshading', 'تصحيح المايكروشيدينغ', 'Microshading Correction', 'permanentMakeup', 600, 90, 7,
    'Reprise d\'un microshading déjà réalisé.',
    'تصحيح مايكروشيدينغ تم عمله سابقاً.',
    'A correction of existing microshading.'),
  menu('Correction micro et tatouage', 'تصحيح المايكرو والتاتو', 'Micro/Tattoo Correction', 'permanentMakeup', 450, 90, 8,
    'Correction d\'un maquillage permanent existant.',
    'تصحيح مكياج دائم موجود.',
    'A correction of existing permanent makeup.'),
];

const coiffureImages = {
  Brushing: 'coiffure_brushing.jpg',
  'Babyliss / Fer': 'coiffure_babyliss.jpg',
  "Pose d'extensions": 'coiffure_extensions.jpg',
  "Stickers d'extension": 'coiffure_stickers.jpg',
  'Effaceur / Gommage': 'coiffure_gommage.jpg',
  'Recharge stickers': 'coiffure_sticker_refill.jpg',
  'Recharge extensions': 'coiffure_extension_refill.jpg',
  'Mèches bonnet': 'coiffure_bonnet.jpg',
  'Mèches papier': 'coiffure_foil.jpg',
  'Mèches ombré': 'coiffure_ombre.jpg',
  'Soin protéine': 'coiffure_protein.jpg',
  'Soin caviar': 'coiffure_caviar.jpg',
  'Soin collagène': 'coiffure_collagen.jpg',
  Coupe: 'coiffure_haircut.jpg',
  'Pointes fourchues': 'coiffure_trim.jpg',
  Coloration: 'coiffure_color.jpg',
  'Coloration racines': 'coiffure_roots.jpg',
  Rinçage: 'coiffure_rinse.jpg',
};

function coiffure(fr, ar, en, section, price, durationMin, sortOrder, dFr, dAr, dEn, extra = {}) {
  return {
    name: { fr, ar, en },
    category: 'coiffure',
    section,
    sortOrder,
    price,
    durationMin,
    description: { fr: dFr, ar: dAr, en: dEn },
    priceFrom: Boolean(extra.priceFrom),
    unit: extra.unit || '',
    image: coiffureImages[fr] || '',
  };
}

const COIFFURE = [
  coiffure('Brushing', 'بروشينغ', 'Brushing', 'hairStyling', 20, 40, 1,
    'Mise en forme au brushing. Prix à partir de 20 DT.',
    'تصفيف بالبروشينغ. السعر ابتداءً من 20 د.ت.',
    'Blow-dry styling. Price from 20 DT.',
    { priceFrom: true }),
  coiffure('Babyliss / Fer', 'بابيليس / مكواة', 'Babyliss / Fer', 'hairStyling', 25, 45, 2,
    'Boucles ou lissage au fer. Prix à partir de 25 DT.',
    'تجعيد أو فرد بالمكواة. السعر ابتداءً من 25 د.ت.',
    'Curls or straightening with irons. Price from 25 DT.',
    { priceFrom: true }),
  coiffure('Pose d\'extensions', 'تركيب الإكستنشن', 'Hair Extension Installation', 'hairStyling', 40, 60, 3,
    'Pose d\'extensions, 40 DT la pièce.',
    'تركيب الإكستنشن، 40 د.ت للقطعة.',
    'Hair extension installation, 40 DT per piece.',
    { unit: 'piece' }),
  coiffure('Stickers d\'extension', 'ملصقات الإكستنشن', 'Extension Stickers', 'hairStyling', 9, 20, 4,
    'Stickers pour extensions, 9 DT la pièce.',
    'ملصقات الإكستنشن، 9 د.ت للقطعة.',
    'Extension stickers, 9 DT per piece.',
    { unit: 'piece' }),
  coiffure('Effaceur / Gommage', 'إفاسور / تقشير', 'Effaceur / Gommage', 'hairStyling', 160, 90, 5,
    'Effaceur ou gommage du cuir chevelu. Prix à partir de 160 DT.',
    'إفاسور أو تقشير لفروة الرأس. السعر ابتداءً من 160 د.ت.',
    'Scalp remover or scrub. Price from 160 DT.',
    { priceFrom: true }),
  coiffure('Recharge stickers', 'إعادة تعبئة الملصقات', 'Sticker Refilling', 'hairStyling', 4, 20, 6,
    'Recharge des stickers, 4 DT la pièce.',
    'إعادة تعبئة الملصقات، 4 د.ت للقطعة.',
    'Sticker refilling, 4 DT per piece.',
    { unit: 'piece' }),
  coiffure('Recharge extensions', 'إعادة تعبئة الإكستنشن', 'Hair Extension Refilling', 'hairStyling', 15, 45, 7,
    'Recharge des extensions, 15 DT la pièce.',
    'إعادة تعبئة الإكستنشن، 15 د.ت للقطعة.',
    'Hair extension refilling, 15 DT per piece.',
    { unit: 'piece' }),
  coiffure('Mèches bonnet', 'خصلات البونيه', 'Bonnet Highlights', 'hairStyling', 120, 120, 8,
    'Mèches au bonnet. Prix à partir de 120 DT.',
    'خصلات بقبعة التلوين. السعر ابتداءً من 120 د.ت.',
    'Highlights with a cap. Price from 120 DT.',
    { priceFrom: true }),
  coiffure('Mèches papier', 'خصلات الورق', 'Papier Highlights', 'hairStyling', 160, 150, 9,
    'Mèches au papier. Prix à partir de 160 DT.',
    'خصلات بورق الألمنيوم. السعر ابتداءً من 160 د.ت.',
    'Foil highlights. Price from 160 DT.',
    { priceFrom: true }),
  coiffure('Mèches ombré', 'خصلات أومبري', 'Ombre Highlights', 'hairStyling', 320, 180, 10,
    'Mèches ombré. Prix à partir de 320 DT.',
    'خصلات أومبري. السعر ابتداءً من 320 د.ت.',
    'Ombre highlights. Price from 320 DT.',
    { priceFrom: true }),
  coiffure('Soin protéine', 'علاج البروتين', 'Protein Treatment', 'hairTreatments', 180, 90, 1,
    'Soin protéiné. Prix à partir de 180 DT.',
    'علاج بالبروتين. السعر ابتداءً من 180 د.ت.',
    'Protein treatment. Price from 180 DT.',
    { priceFrom: true }),
  coiffure('Soin caviar', 'علاج الكافيار', 'Caviar Treatment', 'hairTreatments', 200, 90, 2,
    'Soin au caviar. Prix à partir de 200 DT.',
    'علاج بالكافيار. السعر ابتداءً من 200 د.ت.',
    'Caviar treatment. Price from 200 DT.',
    { priceFrom: true }),
  coiffure('Soin collagène', 'علاج الكولاجين', 'Collagen Treatment', 'hairTreatments', 200, 90, 3,
    'Soin au collagène. Prix à partir de 200 DT.',
    'علاج بالكولاجين. السعر ابتداءً من 200 د.ت.',
    'Collagen treatment. Price from 200 DT.',
    { priceFrom: true }),
  coiffure('Coupe', 'قص الشعر', 'Haircut', 'hairCuts', 60, 60, 1,
    'Coupe de cheveux.',
    'قص الشعر.',
    'Haircut.'),
  coiffure('Pointes fourchues', 'تقليم الأطراف المتقصفة', 'Split Ends Trim', 'hairCuts', 30, 30, 2,
    'Coupe des pointes fourchues.',
    'تقليم الأطراف المتقصفة.',
    'Trim of split ends.'),
  coiffure('Coloration', 'صبغ الشعر', 'Hair Coloring', 'hairCuts', 80, 120, 3,
    'Coloration des cheveux.',
    'صبغ الشعر.',
    'Hair coloring.'),
  coiffure('Coloration racines', 'صبغ الجذور', 'Root Coloring', 'hairCuts', 50, 60, 4,
    'Coloration des racines.',
    'صبغ الجذور.',
    'Root coloring.'),
  coiffure('Rinçage', 'شطف الشعر', 'Hair Rinse', 'hairCuts', 50, 30, 5,
    'Rinçage colorant. Prix à partir de 50 DT.',
    'شطف ملون. السعر ابتداءً من 50 د.ت.',
    'Color rinse. Price from 50 DT.',
    { priceFrom: true }),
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
      doc.tiktok = SALON.tiktok;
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
      for (const key of ['whatsapp', 'mapLink', 'facebook', 'instagram', 'tiktok']) {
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
    if (!doc.tiktok) {
      doc.tiktok = SALON.tiktok;
      changed = true;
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
  const hidden = new Set(
    (await Catalog.findOne({ key: 'catalog' }))?.hiddenCategories || [],
  );
  for (const service of SERVICES) {
    if (hidden.has(service.category)) continue;
    const result = await insertOnce(Service, { 'name.fr': service.name.fr }, {
      ...service,
      isActive: true,
    });
    created += result.created;
    if (service.image && result.doc && result.doc.image !== service.image) {
      result.doc.image = service.image;
      await result.doc.save();
    }
  }
  for (const service of COIFFURE) {
    if (hidden.has(service.category)) continue;
    const existing = await Service.findOne({ 'name.fr': service.name.fr });
    if (!existing) {
      await Service.create({ ...service, isActive: true });
      created += 1;
      continue;
    }
    if (existing.category !== 'coiffure') {
      existing.set({ ...service, isActive: true });
      await existing.save();
    } else if (service.image && existing.image !== service.image) {
      existing.image = service.image;
      await existing.save();
    }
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
