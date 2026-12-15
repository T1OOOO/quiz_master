export const labels = {
  radius:'Лучевая кость', ulna:'Локтевая кость', tibia:'Большеберцовая кость', fibula:'Малоберцовая кость',
  skin: 'Кожа', skull: 'Череп', mandible: 'Нижняя челюсть', teeth: 'Зубы',
  spine_cervical: 'Шейный отдел позвоночника', spine_thoracic: 'Грудной отдел позвоночника',
  spine_lumbar: 'Поясничный отдел позвоночника', clavicle: 'Ключица',
  scapula: 'Лопатка', sternum: 'Грудина', ribs: 'Рёбра', pelvis: 'Таз',
  humerus: 'Плечевая кость', forearm: 'Кости предплечья', hand: 'Кости кисти',
  femur: 'Бедренная кость', lower_leg: 'Кости голени', patella: 'Надколенник', foot: 'Кости стопы',
  heart: 'Сердце', brain: 'Головной мозг', cerebellum: 'Мозжечок', brainstem: 'Ствол мозга',
  eye: 'Глаз', larynx: 'Гортань', pharynx: 'Глотка', trachea: 'Трахея', bronchi: 'Бронхи',
  lung: 'Лёгкое', esophagus: 'Пищевод', stomach: 'Желудок', liver: 'Печень',
  gallbladder: 'Жёлчный пузырь', pancreas: 'Поджелудочная железа', spleen: 'Селезёнка',
  small_intestine: 'Тонкая кишка', colon: 'Толстая кишка', appendix: 'Аппендикс',
  kidney: 'Почка', ureter: 'Мочеточник', bladder: 'Мочевой пузырь', adrenal: 'Надпочечник',
  pituitary: 'Гипофиз', thymus: 'Тимус', tongue: 'Язык', salivary_glands: 'Слюнные железы',
  reproductive: 'Репродуктивные органы', prostate: 'Предстательная железа',
  breast: 'Молочная железа', ovary: 'Яичник', uterus: 'Матка', fallopian_tubes: 'Маточные трубы',
  vagina: 'Влагалище', spinal_cord: 'Спинной мозг', cranial_nerves: 'Черепные нервы',
  aorta: 'Аорта', carotid: 'Сонная артерия', coronary_arteries: 'Коронарные артерии',
  arteries_abdomen: 'Артерии брюшной полости', arteries_thorax: 'Артерии грудной клетки',
  arteries_head: 'Артерии головы', arteries_arm: 'Артерии руки', arteries_leg: 'Артерии ноги',
  arteries_pelvis: 'Артерии таза', pulmonary_vessels: 'Лёгочные сосуды',
  vena_cava_inferior: 'Нижняя полая вена', vena_cava_superior: 'Верхняя полая вена',
  veins_abdomen: 'Вены брюшной полости', veins_thorax: 'Вены грудной клетки',
  veins_arm: 'Вены руки', veins_leg: 'Вены ноги', veins_pelvis: 'Вены таза',
  abdominal_muscles: 'Мышцы живота', back_muscles: 'Мышцы спины', calf: 'Мышцы икры',
  chest_muscles: 'Мышцы груди', deltoid: 'Дельтовидная мышца', diaphragm: 'Диафрагма',
  foot_muscles: 'Мышцы стопы', forearm_muscles: 'Мышцы предплечья', gluteal: 'Ягодичные мышцы',
  hamstrings: 'Задняя группа мышц бедра', hand_muscles: 'Мышцы кисти',
  iliopsoas: 'Подвздошно-поясничная мышца', adductors: 'Приводящие мышцы бедра',
  intercostals: 'Межрёберные мышцы', neck_muscles: 'Мышцы шеи', pelvic_floor: 'Мышцы тазового дна',
  quadriceps: 'Четырёхглавая мышца бедра', rotator_cuff: 'Вращательная манжета плеча',
  shin_muscles: 'Мышцы голени', shoulder_muscles: 'Мышцы плечевого пояса',
  trapezius: 'Трапециевидная мышца', upper_arm_muscles: 'Мышцы плеча',
};

const pairs = {
  clavicle: 'skeleton-pectoral-girdle', scapula: 'skeleton-pectoral-girdle',
  ribs: 'skeleton-thoracic-cage', forearm: 'skeleton-upper-limbs', hand: 'skeleton-upper-limbs',
  lower_leg: 'skeleton-lower-limbs', patella: 'skeleton-lower-limbs', foot: 'skeleton-lower-limbs',
  eye: 'eyes', lung: 'lungs', kidney: 'kidneys', ureter: 'ureters', adrenal: 'adrenals', ovary: 'ovaries',
  breast: 'mammary', carotid: 'blood_vessels', arteries_arm: 'blood_vessels',
  arteries_leg: 'blood_vessels', veins_arm: 'blood_vessels', veins_leg: 'blood_vessels',
};
export const cardIds = {
  ...Object.fromEntries(Object.entries(pairs).flatMap(([base, id]) => [[base + '_l', id], [base + '_r', id]])),
  skin: 'skin', skull: 'skeleton-skull', mandible: 'bone-mandible', teeth: 'skeleton-skull',
  spine_cervical: 'skeleton-vertebral-column', spine_thoracic: 'skeleton-vertebral-column',
  spine_lumbar: 'skeleton-vertebral-column', sternum: 'skeleton-thoracic-cage',
  pelvis: 'skeleton-pelvic-girdle', humerus_l: 'skeleton-upper-limbs', humerus_r: 'skeleton-upper-limbs',
  femur_l: 'skeleton-lower-limbs', femur_r: 'skeleton-lower-limbs',
  heart: 'heart', brain: 'brain', cerebellum: 'brain-cerebellum', spinal_cord: 'spinal_cord',
  larynx: 'larynx', trachea: 'trachea', esophagus: 'esophagus', stomach: 'stomach', liver: 'liver',
  gallbladder: 'gallbladder', pancreas: 'pancreas', spleen: 'spleen',
  colon: 'large_intestine', small_intestine: 'small_intestine', bladder: 'bladder',
  pituitary: 'pituitary', thymus: 'thymus', prostate: 'prostate', uterus: 'uterus',
  fallopian_tubes: 'fallopian_tubes', vagina: 'vagina',
  ...Object.fromEntries([
    'aorta', 'coronary_arteries', 'arteries_abdomen', 'arteries_thorax', 'arteries_head',
    'arteries_pelvis', 'pulmonary_vessels', 'vena_cava_inferior',
    'vena_cava_superior', 'veins_abdomen', 'veins_thorax', 'veins_pelvis',
  ].map((id) => [id, 'blood_vessels'])),
  ...Object.fromEntries(Object.keys(labels).filter((id) => [
    'abdominal_muscles', 'back_muscles', 'calf', 'chest_muscles', 'deltoid', 'diaphragm',
    'foot_muscles', 'forearm_muscles', 'gluteal', 'hamstrings', 'hand_muscles', 'iliopsoas',
    'adductors', 'intercostals', 'neck_muscles', 'pelvic_floor', 'quadriceps', 'rotator_cuff',
    'shin_muscles', 'shoulder_muscles', 'trapezius', 'upper_arm_muscles',
  ].includes(id)).flatMap((id) => [id, id + '_l', id + '_r'].map((key) => [key, 'skeletal_muscles']))),
};

for (const bone of ['tibia','fibula','radius','ulna','femur','patella','humerus','clavicle','scapula']) {
  cardIds[bone + '_l'] = 'bone-left-' + bone;
  cardIds[bone + '_r'] = 'bone-right-' + bone;
}
for (const id of ['appendix','tongue','pharynx','bronchi','brainstem']) cardIds[id] = id;
cardIds.sternum = 'bone-sternum';
