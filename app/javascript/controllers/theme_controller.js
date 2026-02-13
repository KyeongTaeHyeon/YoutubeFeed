import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["icon", "label"]

    connect() {
        console.log("Theme controller connected")
        this.applyTheme()
    }

    applyTheme() {
        const theme = localStorage.getItem('theme')
        const isDark = theme === 'dark' || (!theme && window.matchMedia('(prefers-color-scheme: dark)').matches)

        if (isDark) {
            document.documentElement.classList.add('dark')
            this.updateUI('dark')
        } else {
            document.documentElement.classList.remove('dark')
            this.updateUI('light')
        }
    }

    toggle() {
        console.log("Theme toggle clicked")
        if (document.documentElement.classList.contains('dark')) {
            document.documentElement.classList.remove('dark')
            localStorage.setItem('theme', 'light')
            this.updateUI('light')
        } else {
            document.documentElement.classList.add('dark')
            localStorage.setItem('theme', 'dark')
            this.updateUI('dark')
        }
    }

    updateUI(mode) {
        if (mode === 'dark') {
            // Dark mode is ON -> Show option to switch to White
            if (this.hasIconTarget) {
                this.iconTarget.innerHTML = `
                    <svg xmlns="http://www.w3.org/2000/svg" class="h-5 w-5 text-yellow-500 fill-current" viewBox="0 0 20 20" fill="currentColor">
                        <path fill-rule="evenodd" d="M10 2a1 1 0 011 1v1a1 1 0 11-2 0V3a1 1 0 011-1zm4 8a4 4 0 11-8 0 4 4 0 018 0zm-.464 4.95l.707.707a1 1 0 001.414-1.414l-.707-.707a1 1 0 00-1.414 1.414zm2.12-10.607a1 1 0 010 1.414l-.706.707a1 1 0 11-1.414-1.414l.707-.707a1 1 0 011.414 0zM17 11a1 1 0 100-2h-1a1 1 0 100 2h1zm-7 4a1 1 0 011 1v1a1 1 0 11-2 0v-1a1 1 0 011-1zM5.05 6.464A1 1 0 106.465 5.05l-.708-.707a1 1 0 00-1.414 1.414l.707.707zm1.414 8.486l-.707.707a1 1 0 01-1.414-1.414l.707-.707a1 1 0 011.414 1.414zM4 11a1 1 0 100-2H3a1 1 0 000 2h1z" clip-rule="evenodd" />
                    </svg>`
            }
            if (this.hasLabelTarget) this.labelTarget.textContent = "Switch to White Mode"
        } else {
            // Light mode is ON -> Show option to switch to Dark
            if (this.hasIconTarget) {
                this.iconTarget.innerHTML = `
                    <svg xmlns="http://www.w3.org/2000/svg" class="h-5 w-5 text-indigo-500" viewBox="0 0 20 20" fill="currentColor">
                        <path d="M17.293 13.293A8 8 0 016.707 2.707a8.001 8.001 0 1010.586 10.586z" />
                    </svg>`
            }
            if (this.hasLabelTarget) this.labelTarget.textContent = "Switch to Dark Mode"
        }
    }
}
