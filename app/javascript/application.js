// Entry point for the build script in your package.json
import { Turbo } from "@hotwired/turbo-rails"
window.Turbo = Turbo;
import "./controllers"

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
