// Entry point for the build script in your package.json
import "@hotwired/turbo-rails"
import "./controllers"
// import "trix"
// import "@rails/actiontext"

// Libraries
// import "@blaze/atoms/dist"
// import "blueimp-canvas-to-blob/js/canvas-to-blob"
import "image-capture/src/imagecapture"

// Custom
import "./modules/alerts.js"
import "./modules/modal.js"
import "./modules/animation.js"
import "./modules/scroller.js"
import "./modules/mobile-menu.js"
import "./modules/capture_photo.js"

import Bridge from "./turbo_bridge.js";
window.bridge = Bridge;

// TODO: Fix when devise fixed for Turbo
// window.goHome = function () {
//   // the failures/errors work fine, just not the success paths
//   setTimeout(function () {
//     if (document.querySelector("#toast_flash").innerHTML.length === 0) {
//       location.href = "/";
//     }
//   }, 750);
// };

// window.addEventListener("turbo:submit-end", (submitEvent) => {
//   window.e = submitEvent;
// });
