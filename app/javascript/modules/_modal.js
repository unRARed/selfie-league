window.addEventListener('turbo:frame-load', (loadEvent) => {
  console.log('loaded');
  const modal = document.querySelectorAll('.b-modal')[0];
  const modalItems = document.querySelectorAll('.b-modal-item');

  modalItems.forEach( (mi) => {
    mi.addEventListener('click', (clickEvent, elem) => {
      let content = mi.querySelector("[type='modal-content']");
      modal.innerHTML = content.innerHTML;
      modal.style.display = "block";
      modal.addEventListener('click', (clickEvent, elem) => {
        modal.style.display = "none";
        modal.innerHTML = "";
      });
    });
  });
})
