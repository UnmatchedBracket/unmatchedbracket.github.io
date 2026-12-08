let wabt = window.wabt = await WabtModule()

let imports = {
    console: {
        log: console.log
    }
  }

async function wat2instance(wat) {
    let bin = wabt.parseWat("wat.wat", wat).toBinary({}).buffer

    return (await WebAssembly.instantiate(bin, imports)).instance;
}

window.onload = () => {
    [...document.getElementsByTagName("wasm")].forEach(async e => {
        let day = e.getAttribute("day")
        let part = e.getAttribute("part")
        let outputType = e.getAttribute("outputType")
        // let wasm = await wat2instance(await (await fetch(`wat/d${day}p${part}.wat`)).arrayBuffer())
        // let input = await (await fetch(`input/d${day}.txt`)).arrayBuffer()
        let wat, input

        let waturl = `wat/d${day}p${part}.wat`
        
        let el, outerel, output
        e.appendChild(outerel = document.createElement("span"))
        // outerel.innerHTML = `Day <glow>${day}</glow>, Part <glow>${part}</glow><br/>Answer: `
        outerel.innerHTML = `Answer for <b>Part <glow>${part}</glow></b>: `
        outerel.appendChild(output = document.createElement("div"))
        output.classList = "output"
        output.innerHTML = `<i>...</i>`
        outerel.appendChild(document.createTextNode(" "))
        outerel.appendChild(el = document.createElement("run"))
        let currentlyRunning = false
        el.onclick = () => {
            if (currentlyRunning) return
            (async () => {
                try {
                    output.classList.remove("em")
                    if (!wat) {
                        output.innerHTML = `<i>loading wat...</i>`
                        wat = await (await fetch(waturl)).text()
                    }
                    output.innerHTML = `<i>loading wasm...</i>`
                    let wasm = await wat2instance(wat)
                    if (!input && wasm.exports.inputmem) {
                        output.innerHTML = `<i>loading input...</i>`
                        input = await (await fetch(`input/d${day}.txt`)).arrayBuffer()
                    }
                    new Uint8Array(wasm.exports.inputmem.buffer).set(new Uint8Array(input))
                    output.innerHTML = `<i>running...</i>`
                    await new Promise(r => requestAnimationFrame(r));
                    await new Promise(r => requestAnimationFrame(r)); // this allows the browser to show 'running...' at all
                    let result = wasm.exports.run()
                    if (outputType == "memstring") {
                        output.innerText = new TextDecoder().decode(
                            wasm.exports.inputmem.buffer.slice(result[0], result[0]+result[1])
                        )
                    } else {
                        output.innerText = result
                    }
                    output.classList.add("em")
                } catch (e) {
                    console.error(e)
                    output.innerHTML = `<i>error, whoops!</i>`
                }
            })().finally(() => currentlyRunning = false)
        }
        el.innerText = "[run]"
        outerel.appendChild(document.createTextNode(" or "))
        outerel.appendChild(el = document.createElement("a"))
        el.innerText = " [view source]"
        el.href = "/viewer?f=" + new URL(waturl, window.location).pathname
        // outerel.appendChild(el = document.createElement("span"))
        // el.innerText = ")"
    })
}