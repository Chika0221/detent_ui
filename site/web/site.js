// Page-wide switches: Dark, High contrast, Reduced motion.
// The HTML page owns them; the Flutter views follow through
// window.detentApplySettings (installed by lib/bridge.dart).
(() => {
  const root = document.documentElement;
  const media = (q) => window.matchMedia(q).matches;
  const load = () => {
    try {
      return JSON.parse(localStorage.getItem('detent-site-settings') ?? 'null');
    } catch {
      return null;
    }
  };
  const save = (s) => {
    try {
      localStorage.setItem('detent-site-settings', JSON.stringify(s));
    } catch {
      // Storage is a convenience only.
    }
  };

  const settings = {
    dark: media('(prefers-color-scheme: dark)'),
    highContrast: media('(prefers-contrast: more)'),
    reducedMotion: media('(prefers-reduced-motion: reduce)'),
    ...load(),
  };
  // Read by lib/bridge.dart when the Flutter app starts.
  window.detentSettings = settings;

  const paint = () => {
    root.dataset.theme = settings.dark ? 'dark' : 'light';
    root.dataset.contrast = settings.highContrast ? 'high' : 'normal';
    root.dataset.motion = settings.reducedMotion ? 'reduced' : 'full';
    for (const button of document.querySelectorAll('[data-setting]')) {
      button.setAttribute('aria-pressed', String(settings[button.dataset.setting]));
    }
  };
  paint();

  document.addEventListener('DOMContentLoaded', () => {
    paint();
    for (const button of document.querySelectorAll('[data-setting]')) {
      button.addEventListener('click', () => {
        const key = button.dataset.setting;
        settings[key] = !settings[key];
        save(settings);
        paint();
        window.detentApplySettings?.({ ...settings });
      });
    }
    for (const button of document.querySelectorAll('[data-copy]')) {
      button.addEventListener('click', async () => {
        const code = document.getElementById(button.dataset.copy)?.innerText ?? '';
        try {
          await navigator.clipboard.writeText(code);
          button.textContent = 'コピーしました';
        } catch {
          button.textContent = 'コピーできません';
        }
        setTimeout(() => (button.textContent = 'コピー'), 1600);
      });
    }
  });
})();
