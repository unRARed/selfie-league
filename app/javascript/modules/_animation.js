document.documentElement.style.setProperty('--animate-duration', '1s');

document.addEventListener("turbo:before-fetch-response", (event)=>{
  if (event.target.action==="remove"){
    const targetFrame=document.getElementById(event.target.target)
    if (targetFrame.dataset.animateOut){
      event.preventDefault()
      const elementBeingAnimated = targetFrame
      elementBeingAnimated.classList.add(targetFrame.dataset.animateOut)
      elementBeingAnimated.addEventListener("animationend",()=> {
        targetFrame.remove()
      })
    }
  }
})
