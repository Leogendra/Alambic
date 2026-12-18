// Drives the notification demo of the hero and the arrows of the screen
// gallery. The page reads the same without it: the demo then stays still.

// The test notification of the app (docs/features/7-notifications.md).
const card = {
  question: 'What is the capital of Peru?',
  answer: 'Lima',
  outcomes: {
    correct: {
      title: 'Correct, next in 2 d',
      hint: 'The card comes back in 2 days, at your notification time.',
    },
    again: {
      title: 'Missed, next in 1 d',
      hint: 'The card comes back tomorrow, at your notification time.',
    },
  },
};

const askedButtons = [['again', 'Again'], ['reveal', 'Reveal'], ['correct', 'Correct']];
const revealedButtons = [['again', 'Again'], ['hide', 'Hide'], ['correct', 'Correct']];

// The app closes an answered notification after 5 seconds.
const closeDelayMs = 5000;
const closeAnimationMs = 300;

function setUpDemo() {
  const notification = document.getElementById('demo');
  const title = document.getElementById('demo-title');
  const body = document.getElementById('demo-body');
  const actions = document.getElementById('demo-actions');
  const hint = document.getElementById('demo-hint');
  const replay = document.getElementById('demo-replay');
  const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)');
  let closeTimer;

  function showButtons(buttons, focusIndex) {
    actions.replaceChildren(...buttons.map(([action, label]) => {
      const button = document.createElement('button');
      button.type = 'button';
      button.dataset.action = action;
      button.textContent = label;
      return button;
    }));
    actions.children[focusIndex]?.focus();
  }

  function ask(focusIndex) {
    clearTimeout(closeTimer);
    notification.hidden = false;
    notification.classList.remove('is-closing');
    title.textContent = card.question;
    body.hidden = true;
    showButtons(askedButtons, focusIndex);
    hint.textContent = 'Try it: tap Reveal, then Correct or Again.';
    replay.hidden = true;
  }

  function reveal(focusIndex) {
    body.textContent = card.answer;
    body.hidden = false;
    showButtons(revealedButtons, focusIndex);
  }

  function answer(outcome) {
    title.textContent = card.outcomes[outcome].title;
    body.textContent = card.answer;
    body.hidden = false;
    actions.replaceChildren();
    hint.textContent = card.outcomes[outcome].hint;
    closeTimer = setTimeout(close, closeDelayMs);
  }

  function close() {
    const hadFocus = notification.contains(document.activeElement)
      || document.activeElement === document.body;
    notification.classList.add('is-closing');
    setTimeout(() => {
      notification.hidden = true;
      replay.hidden = false;
      if (hadFocus) replay.focus();
    }, reducedMotion.matches ? 0 : closeAnimationMs);
  }

  actions.addEventListener('click', (event) => {
    const button = event.target.closest('button');
    if (!button) return;
    const index = [...actions.children].indexOf(button);
    switch (button.dataset.action) {
      case 'reveal':
        reveal(index);
        break;
      case 'hide':
        ask(index);
        break;
      case 'correct':
      case 'again':
        answer(button.dataset.action);
        break;
    }
  });
  replay.addEventListener('click', () => ask(1));
  ask();
}

function setUpGallery() {
  const shots = document.getElementById('shots');
  const controls = document.querySelector('.scroll-buttons');
  const [previous, next] = controls.querySelectorAll('[data-scroll]');

  function updateButtons() {
    previous.disabled = shots.scrollLeft <= 1;
    next.disabled = shots.scrollLeft + shots.clientWidth >= shots.scrollWidth - 1;
  }

  controls.hidden = false;
  controls.addEventListener('click', (event) => {
    const direction = Number(event.target.closest('[data-scroll]')?.dataset.scroll);
    if (!direction) return;
    const shot = shots.querySelector('.shot');
    const step = shot.offsetWidth + parseFloat(getComputedStyle(shots).columnGap);
    shots.scrollBy({ left: direction * 2 * step });
  });
  shots.addEventListener('scroll', updateButtons, { passive: true });
  window.addEventListener('resize', updateButtons);
  updateButtons();
}

setUpDemo();
setUpGallery();
