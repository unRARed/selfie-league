loads = 0;
function handleAlert() {
  loads++;
  console.log(loads);
  setTimeout(function () {
    // console.log(evt.detail.fetchResponse);
    console.log('event fired');

    const alerts = document.querySelectorAll('.c-alert');
    if (!alerts.length) { return; }

    console.log('had alerts');
    alerts.forEach( (a) => {
      if (a.classList.contains("c-alert--toast")) {
        if (a.classList.contains("b-alert--handled")) { return; }

        a.classList.add("b-alert--handled");
        console.log('setting timeout');
        setTimeout(function () {
          a.remove();
        }, 3000);
      }

      let closeButton = a.querySelector(".c-button--close");
      if (!closeButton) { return; }

      closeButton.addEventListener('click', (clickEvent, elem) => {
        let container = closeButton.closest('.c-alert');
        container.remove();
      });
    });
  }, 250);
}
// Apply on initial page load
window.addEventListener('turbo:load', handleAlert, false);
// Apply after turbo-frame changed/rendered
window.addEventListener('turbo:before-stream-render', handleAlert, false);
