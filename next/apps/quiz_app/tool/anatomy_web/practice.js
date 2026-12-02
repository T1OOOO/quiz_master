export const decks = {
  organs: [
    ['brain', 'Головной мозг', 'Brain'],
    ['heart', 'Сердце', 'Heart'],
    ['lung', 'Лёгкое (любое)', 'Either lung'],
    ['liver', 'Печень', 'Liver'],
    ['stomach', 'Желудок', 'Stomach'],
    ['bladder', 'Мочевой пузырь', 'Bladder'],
    ['kidney', 'Почка (любая)', 'Either kidney'],
    ['spleen', 'Селезёнка', 'Spleen'],
  ],
  skeleton: [
    ['skull', 'Череп', 'Skull'],
    ['mandible', 'Нижняя челюсть', 'Lower jaw'],
    ['sternum', 'Грудина', 'Sternum'],
    ['pelvis', 'Таз', 'Pelvis'],
    ['humerus', 'Плечевая кость (любая)', 'Either humerus'],
    ['femur', 'Бедренная кость (любая)', 'Either femur'],
    ['patella', 'Надколенник (любой)', 'Either kneecap'],
    ['scapula', 'Лопатка (любая)', 'Either shoulder blade'],
  ],
};

export const matches = (question, mesh) =>
  mesh === question || mesh === question + '_l' || mesh === question + '_r';

export function drawRound(layer) {
  const questions = [...decks[layer]];
  for (let i = questions.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [questions[i], questions[j]] = [questions[j], questions[i]];
  }
  return questions.slice(0, 6);
}
