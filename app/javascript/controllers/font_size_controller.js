import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["sizeLabel"]

    static sizes = ["text-sm", "text-base", "text-lg"]
    static sizeNames = ["Small", "Normal", "Large"]

    connect() {
        const savedIndex = parseInt(localStorage.getItem("fontSizeIndex") || "1")
        this.currentIndex = savedIndex
        this.applySize()
    }

    cycle() {
        this.currentIndex = (this.currentIndex + 1) % this.constructor.sizes.length
        localStorage.setItem("fontSizeIndex", this.currentIndex.toString())
        this.applySize()
    }

    applySize() {
        const main = document.querySelector("main")
        if (!main) return

        // Remove all size classes, then add current
        this.constructor.sizes.forEach(s => main.classList.remove(s))
        main.classList.add(this.constructor.sizes[this.currentIndex])

        if (this.hasSizeLabelTarget) {
            this.sizeLabelTarget.textContent = this.constructor.sizeNames[this.currentIndex]
        }
    }
}
