// Copy buttons in the text boxes (layouts/_markup/render-codeblock.html)
(function () {
  document.querySelectorAll('.csg-copy').forEach(function (box) {
    const code = box.querySelector('code');
    const button = box.querySelector('.csg-copy-button');
    const status = box.querySelector('.csg-copy-status');
    let timer;

    function show(message, copied) {
      clearTimeout(timer);
      status.textContent = message;
      box.classList.toggle('csg-copied', copied);
      timer = setTimeout(function () {
        status.textContent = '';
        box.classList.remove('csg-copied');
      }, copied ? 2000 : 6000);
    }

    button.hidden = false;
    button.addEventListener('click', async function () {
      try {
        await navigator.clipboard.writeText(code.textContent.trim());
        show('تم النسخ', true);
      } catch (error) {
        // Copying is blocked: select the text so the reader can copy it
        window.getSelection().selectAllChildren(code);
        show('تعذر النسخ. النص محدد الآن، ويمكنك نسخه بنفسك.', false);
      }
    });
  });
})();
