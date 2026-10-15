/** @type {HTMLInputElement} */
let slider = document.getElementById("username")
let preview = document.getElementById("preview")
let charset = "abcdefghijklmnopqrstuvwxyz01234567890_."

const CHARTYPES = BigInt(charset.length)
const CHARCOUNT = 8n

let max = 1n
let layermins = [0n]

for (let i = 1n; i <= CHARCOUNT; i++) {
    layermins.push(max)
    let lvl = 1n
    for (let j = 0n; j < i; j++) {
        lvl *= BigInt(charset.length)
    }
    max += lvl
}
layermins.push(max)
console.log(max)

slider.max = max-1n

slider.oninput = function () {
    let n = BigInt(slider.valueAsNumber)
    console.log(n)
    let len = 0
    while (n >= layermins[len+1]) {
        len++
    }
    if (len == 0) {
        preview.classList = "none"
        preview.innerText = "(use slider)"
    } else {
        n -= layermins[len]
        let str = ""
        for (let i = 0; i < len; i++) {
            str = charset.at(Number(n % CHARTYPES)) + str
            n /= CHARTYPES
        }
        preview.classList = ""
        preview.innerText = str
    }
}