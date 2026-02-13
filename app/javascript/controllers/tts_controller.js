import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["button", "icon"]
    static values = {
        text: String,
        lang: { type: String, default: "ko-KR" },
        rate: { type: Number, default: 1.0 }
    }

    connect() {
        if (!('speechSynthesis' in window)) {
            this.element.style.display = 'none'
            console.warn("TTS not supported in this browser.")
        }
    }

    speak(event) {
        event.preventDefault()

        if (window.speechSynthesis.speaking) {
            window.speechSynthesis.cancel()
            this.updateIcon('play')
            return
        }

        const utterance = new SpeechSynthesisUtterance(this.textValue)
        utterance.lang = this.langValue
        utterance.rate = this.rateValue

        utterance.onend = () => {
            this.updateIcon('play')
        }

        utterance.onerror = (e) => {
            console.error("TTS Error:", e)
            this.updateIcon('play')
        }

        window.speechSynthesis.speak(utterance)
        this.updateIcon('stop')
    }

    updateIcon(state) {
        if (!this.hasIconTarget) return

        if (state === 'stop') {
            // Show Stop/Pause Icon
            this.iconTarget.innerHTML = `
        <svg xmlns="http://www.w3.org/2000/svg" class="h-5 w-5 animate-pulse text-red-500" viewBox="0 0 20 20" fill="currentColor">
          <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8 7a1 1 0 00-1 1v4a1 1 0 001 1h4a1 1 0 001-1V8a1 1 0 00-1-1H8z" clip-rule="evenodd" />
        </svg>
      `
        } else {
            // Show Play Icon
            this.iconTarget.innerHTML = `
        <svg xmlns="http://www.w3.org/2000/svg" class="h-5 w-5 text-gray-500 hover:text-indigo-600" viewBox="0 0 20 20" fill="currentColor">
          <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM9.555 7.168A1 1 0 008 8v4a1 1 0 001.555.832l3-2a1 1 0 000-1.664l-3-2z" clip-rule="evenodd" />
        </svg>
      `
        }
    }
}
