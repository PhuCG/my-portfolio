// The page's only script: reveal on scroll, count-up, marquee pause, and
// pausing decorative animations while they are off screen.
const still = matchMedia('(prefers-reduced-motion: reduce)').matches;

// Tech band: Pause / Play button (WCAG 2.2.2).
const band = document.getElementById('band');
const pause = document.getElementById('pause');
pause?.addEventListener('click', () => {
  const p = band!.classList.toggle('paused');
  pause.setAttribute('aria-pressed', String(p));
  pause.textContent = p ? pause.dataset.play! : pause.dataset.pause!;
});

// Pause the hero cluster and both marquees while off screen.
const idle = new IntersectionObserver((es) => {
  for (const e of es) e.target.classList.toggle('off', !e.isIntersecting);
});
document.querySelectorAll('.hero, .band').forEach((el) => idle.observe(el));

function countUp(el: HTMLElement) {
  const to = Number(el.dataset.count);
  if (still || !Number.isFinite(to)) return;
  const t0 = performance.now();
  const d = 1100;
  const step = (t: number) => {
    const k = Math.min(1, (t - t0) / d);
    el.textContent = String(Math.round(to * (1 - Math.pow(1 - k, 3))));
    if (k < 1) requestAnimationFrame(step);
  };
  el.textContent = '0';
  requestAnimationFrame(step);
}

const reveal = new IntersectionObserver(
  (es) => {
    for (const e of es) {
      if (!e.isIntersecting) continue;
      e.target.classList.add('in');
      e.target.querySelectorAll<HTMLElement>('[data-count]').forEach(countUp);
      reveal.unobserve(e.target);
    }
  },
  { threshold: 0.08 },
);
const rvs = document.querySelectorAll<HTMLElement>('.rv');
rvs.forEach((el) => reveal.observe(el));
// Safety net: anything already on screen after 1.2 s shows anyway.
setTimeout(() => {
  rvs.forEach((el) => {
    if (!el.classList.contains('in') && el.getBoundingClientRect().top < innerHeight) el.classList.add('in');
  });
}, 1200);

// Keyboard focus that lands inside a hidden block reveals it at once.
document.addEventListener('focusin', (e) => {
  const rv = (e.target as HTMLElement).closest?.('.rv');
  if (rv && !rv.classList.contains('in')) rv.classList.add('in');
});
