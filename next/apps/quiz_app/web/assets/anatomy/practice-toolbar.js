const params = new URLSearchParams(location.search);
const english = params.get('lang') === 'en';

for (const [selectId, groupId, label, labels] of [
  ['body-model', 'model-actions', english ? 'Body model' : 'Модель тела',
    english ? ['Detailed', 'Male', 'Female'] : ['Детально', 'Мужская', 'Женская']],
  ['practice-mode', 'practice-modes', english ? 'Atlas mode' : 'Режим атласа',
    english ? ['Atlas', 'Find an organ', 'Find a bone'] : ['Атлас', 'Квиз · органы', 'Квиз · кости']],
]) {
  const select = document.getElementById(selectId);
  const group = document.getElementById(groupId);
  group.setAttribute('aria-label', label);
  const buttons = [...select.options].map((option, index) => {
    const button = document.createElement('button');
    button.type = 'button';
    button.textContent = labels[index];
    button.addEventListener('click', () => {
      if (select.value === option.value) return;
      select.value = option.value;
      select.dispatchEvent(new Event('change'));
    });
    group.append(button);
    return button;
  });
  const update = () => {
    buttons.forEach((button, index) => {
      button.disabled = select.disabled;
      button.setAttribute('aria-pressed', String(select.selectedIndex === index));
    });
  };
  select.addEventListener('change', update);
  // The viewer enables and initializes the mode together when ready.
  new MutationObserver(update).observe(select, { attributes: true, attributeFilter: ['disabled'] });
  update();
}
