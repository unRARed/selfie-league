window.addEventListener('DOMContentLoaded', () => {
  function handleAlert() {
    const alerts = document.querySelectorAll('.c-alert');

    alerts.forEach( (a) => {
      let closeButton = a.querySelector(".c-button--close");
      if (!closeButton) { return; }

      closeButton.addEventListener('click', (clickEvent, elem) => {
        let container = closeButton.closest('.c-alert');
        container.remove();
      });
    });
  }
  window.addEventListener('turbo:frame-load', handleAlert, false);
  window.addEventListener('turbo:load', handleAlert, false);
});
