// From https://github.com/gorails-screencasts/\
//  hotwire-dynamic-select/blob/master/\
//  app/javascript/controllers/select_controller.js
import { Controller } from "@hotwired/stimulus"
import { get } from "@rails/request.js"

export default class extends Controller {
  static targets = ["select"]
  static values = { url: String, param: String }

  connect() {
    console.log('select connected')
    if (this.selectTarget.id !== "") { return; }

    this.selectTarget.id = Math.random().toString(36)
  }

  change(event) {
    console.log('select changed')
    let params = new URLSearchParams()
    params.append(this.paramValue, event.target.selectedOptions[0].value)
    params.append("target", this.selectTarget.id)

    console.log(params)

    get(`${this.urlValue}?${params}`, {
      responseKind: "turbo-stream"
    })
  }
}
