document.documentElement.style.setProperty('--animate-duration', '.5s');
document.addEventListener("turbo:before-fetch-response", (event)=>{
  console.log('get here')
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
