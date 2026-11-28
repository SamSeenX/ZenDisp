/**
 * Interactive Hero macOS Control Center Playground
 * Provides real-time reactive feedback for display toggling, HiDPI scaling, and aspect ratios.
 */

export function initHeroPlayground() {
  const powerSwitch = document.getElementById('demo-power-toggle');
  const displayStatus = document.getElementById('demo-display-status');
  const screenCanvas = document.getElementById('demo-screen-canvas');
  const screenResolution = document.getElementById('demo-screen-res');
  const screenDensity = document.getElementById('demo-screen-density');
  const scalePills = document.querySelectorAll('.demo-scale-pill');
  const presetBtns = document.querySelectorAll('.demo-preset-launch');

  if (!powerSwitch || !screenCanvas) return;

  let isPoweredOn = true;
  let currentScale = '2x';
  let currentPreset = {
    name: '16:9 Modern Widescreen',
    logicalW: 1920,
    logicalH: 1080,
    aspect: '16 / 9'
  };

  function updateDisplayState() {
    if (!isPoweredOn) {
      screenCanvas.classList.add('is-off');
      powerSwitch.classList.remove('is-active');
      if (displayStatus) displayStatus.textContent = 'Disconnected';
      return;
    }

    screenCanvas.classList.remove('is-off');
    powerSwitch.classList.add('is-active');
    if (displayStatus) displayStatus.textContent = 'Connected (60 FPS)';

    const scaleMult = currentScale === '3x' ? 3 : currentScale === '2x' ? 2 : 1;
    const backingW = currentPreset.logicalW * scaleMult;
    const backingH = currentPreset.logicalH * scaleMult;
    const dpi = currentScale === '3x' ? 330 : currentScale === '2x' ? 220 : 110;

    if (screenResolution) {
      screenResolution.textContent = `${currentPreset.logicalW} × ${currentPreset.logicalH} (${backingW} × ${backingH} Backing Store)`;
    }
    if (screenDensity) {
      screenDensity.textContent = `${currentScale} Retina (${dpi} DPI)`;
    }
    screenCanvas.style.aspectRatio = currentPreset.aspect;
  }

  powerSwitch.addEventListener('click', () => {
    isPoweredOn = !isPoweredOn;
    updateDisplayState();
  });

  scalePills.forEach(pill => {
    pill.addEventListener('click', (e) => {
      e.preventDefault();
      scalePills.forEach(p => p.classList.remove('active'));
      pill.classList.add('active');
      currentScale = pill.getAttribute('data-scale') || '2x';
      if (!isPoweredOn) isPoweredOn = true;
      updateDisplayState();
    });
  });

  presetBtns.forEach(btn => {
    btn.addEventListener('click', (e) => {
      e.preventDefault();
      const presetName = btn.getAttribute('data-preset');
      if (presetName === '16:10') {
        currentPreset = { name: '16:10 Productivity', logicalW: 1920, logicalH: 1200, aspect: '16 / 10' };
      } else if (presetName === '3:2') {
        currentPreset = { name: '3:2 Coding Suite', logicalW: 2160, logicalH: 1440, aspect: '3 / 2' };
      } else if (presetName === '9:16') {
        currentPreset = { name: '9:16 Tall Portrait', logicalW: 1080, logicalH: 1920, aspect: '9 / 16' };
      } else {
        currentPreset = { name: '16:9 Widescreen', logicalW: 1920, logicalH: 1080, aspect: '16 / 9' };
      }
      if (!isPoweredOn) isPoweredOn = true;
      updateDisplayState();
    });
  });

  // Global Panic Reset and Cursor warp simulation
  const panicBtn = document.getElementById('demo-panic-btn');
  const releaseBtn = document.getElementById('demo-release-btn');
  const toast = document.getElementById('demo-toast');

  function showToast(msg) {
    if (!toast) return;
    toast.textContent = msg;
    toast.classList.add('visible');
    setTimeout(() => { toast.classList.remove('visible'); }, 2200);
  }

  if (panicBtn) {
    panicBtn.addEventListener('click', () => {
      isPoweredOn = false;
      updateDisplayState();
      showToast('Panic Reset: Displays safely terminated');
    });
  }

  if (releaseBtn) {
    releaseBtn.addEventListener('click', () => {
      showToast('Cursor Warped: Pointer moved to primary screen center');
    });
  }

  updateDisplayState();
}
