'use strict';
// Native controls handle volume, pause and fullscreen. A hidden tab must
// never restart its sound just because the user comes back to the browser.
const village = document.querySelector('video');
document.addEventListener('visibilitychange', () => {
  if (document.hidden) village.pause();
});
window.addEventListener('pagehide', () => village.pause());
