// Drives the notification demo of the hero, the reveals on scroll and the
// small examples of How it works. The page reads the same without it: the
// demo then stays still and every block shows at once.

// The test notification of the app (docs/features/7-notifications.md).
const card = {
  question: 'What is the capital of Peru?',
  answer: 'Lima',
  outcomes: {
    correct: { title: 'Correct, next in 2 d' },
    again: { title: 'Missed, next in 1 d' },
  },
};

const askedButtons = [['again', 'Again'], ['reveal', 'Reveal'], ['correct', 'Correct']];
const revealedButtons = [['again', 'Again'], ['hide', 'Hide'], ['correct', 'Correct']];

// The app closes an answered notification after 5 seconds.
const closeDelayMs = 5000;
const closeAnimationMs = 250;

const easeOut = 'cubic-bezier(0.16, 1, 0.3, 1)';
const easePop = 'cubic-bezier(0.34, 1.56, 0.64, 1)';
const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)');

function animate(element, keyframes, options) {
  if (!reducedMotion.matches) element.animate(keyframes, options);
}

function setUpDemo() {
  const notification = document.getElementById('demo');
  const title = document.getElementById('demo-title');
  const body = document.getElementById('demo-body');
  const actions = document.getElementById('demo-actions');
  const replay = document.getElementById('demo-replay');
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
    replay.hidden = true;
  }

  function reveal(focusIndex) {
    body.textContent = card.answer;
    body.hidden = false;
    showButtons(revealedButtons, focusIndex);
  }

  function answer(outcome) {
    title.textContent = card.outcomes[outcome].title;
    animate(title, [{ opacity: 0, transform: 'translateY(4px)' }, { opacity: 1, transform: 'none' }],
      { duration: 220, easing: easeOut });
    body.textContent = card.answer;
    body.hidden = false;
    actions.replaceChildren();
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
  replay.addEventListener('click', () => {
    ask(1);
    // The card arrives again, as on the first load.
    animate(notification, [{ opacity: 0, transform: 'translateY(-28px) scale(0.96)' }, { opacity: 1, transform: 'none' }],
      { duration: 550, easing: easePop });
  });
  ask();
}

// Adds .is-visible to each [data-reveal] block when it enters the screen;
// styles.css hides them until then.
function setUpReveal() {
  const blocks = document.querySelectorAll('[data-reveal]');
  if (reducedMotion.matches || !('IntersectionObserver' in window)) {
    blocks.forEach((block) => block.classList.add('is-visible'));
    return;
  }
  const observer = new IntersectionObserver((entries) => {
    for (const entry of entries) {
      if (!entry.isIntersecting) continue;
      entry.target.classList.add('is-visible');
      observer.unobserve(entry.target);
    }
  }, { rootMargin: '0px 0px -10% 0px' });
  blocks.forEach((block) => observer.observe(block));
}

// A second copy of the themes follows the first, so the loop has no seam.
function setUpMarquee() {
  if (reducedMotion.matches) return;
  const marquee = document.querySelector('.marquee');
  const copy = marquee.querySelector('.marquee-track').cloneNode(true);
  copy.setAttribute('aria-hidden', 'true');
  marquee.append(copy);
  marquee.classList.add('is-looping');
}

function setUpStepper() {
  const output = document.getElementById('per-day');
  const stepper = output.closest('.stepper');
  const [fewer, more] = stepper.querySelectorAll('[data-step]');
  const min = 1;
  const max = 20;

  stepper.addEventListener('click', (event) => {
    const step = Number(event.target.closest('[data-step]')?.dataset.step);
    if (!step) return;
    const value = Math.min(Math.max(Number(output.textContent) + step, min), max);
    output.textContent = value;
    fewer.disabled = value === min;
    more.disabled = value === max;
    animate(output, [{ transform: `translateY(${step * 6}px)`, opacity: 0.4 }, { transform: 'none', opacity: 1 }],
      { duration: 240, easing: easePop });
  });
}

setUpDemo();
setUpReveal();
setUpMarquee();
setUpStepper();
