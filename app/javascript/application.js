// Entry point for the build script in your package.json
import { Turbo } from "@hotwired/turbo-rails";
window.Turbo = Turbo;
import "./controllers"

// Libraries
// import "@blaze/atoms/dist"
// import "blueimp-canvas-to-blob/js/canvas-to-blob"
import "image-capture/src/imagecapture"

// Custom
import "./modules/_alerts.js"
import "./modules/_modal.js"
import "./modules/_animation.js"
import "./modules/_scroller.js"
import "./modules/_mobile-menu.js"
import "./modules/capture_photo.js"
