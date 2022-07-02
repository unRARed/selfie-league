window.document.addEventListener('turbo:load', () => {
  /*
    Copyright 2017 Google Inc.

    Licensed under the Apache License, Version 2.0 (the "License");
  */

  'use strict';

  var cam = document.querySelector('.c-camera');

  if (!cam) { return; }

  // window.isSecureContext could be used for Chrome
  var isSecureOrigin = location.protocol === 'https:' ||
  location.host === 'localhost';
  if (!isSecureOrigin) {
    alert('getUserMedia() must be run from a secure origin: HTTPS or localhost.' +
      '\n\nChanging protocol to HTTPS');
    location.protocol = 'HTTPS';
  }

  var constraints;
  var imageCapture;
  var mediaStream;
  var isSnapped = false;

  var cam = document.querySelector('.c-camera');

  var canvas = cam.querySelector('canvas');
  var img = cam.querySelector('img');
  var video = cam.querySelector('video');
  var shutterButton = cam.querySelector('#grabFrame');
  var retakeButton = cam.querySelector('#retakePhoto');
  var fitButton = cam.querySelector('#fitCamera');
  var submitButton = cam.querySelector('#submitSelfie');
  var form = cam.querySelector('form');
  var device;

  shutterButton.onclick = grabFrame;
  getStream;

  // Get a list of available media input (and output) devices
  // then get a MediaStream for the currently selected input device
  navigator.mediaDevices.enumerateDevices()
    .then(gotDevices)
    .catch(error => {
      console.log('enumerateDevices() error: ', error);
    })
    .then(getStream);

  // From the list of media devices available, get a video
  // stream from the default camera source.
  function gotDevices(deviceInfos) {
    device = deviceInfos.deviceInfos;
  }

  // Get a video stream from the default/first camera source.
  function getStream() {
    if (mediaStream) {
      mediaStream.getTracks().forEach(track => {
        track.stop();
      });
    }
    var videoSource = device;
    constraints = {
      video: {deviceId: videoSource ? {exact: videoSource} : undefined}
    };
    navigator.mediaDevices.getUserMedia(constraints)
      .then(gotStream)
      .catch(error => {
        console.log('getUserMedia error: ', error);
      });
  }

  // Display the stream from the currently selected camera
  // source, and then create an ImageCapture object, using
  // the video from the stream.
  function gotStream(stream) {
    console.log('getUserMedia() got stream: ', stream);
    mediaStream = stream;
    video.srcObject = stream;
    video.classList.remove('u-hidden');
    shutterButton.classList.remove('u-hidden');
    imageCapture = new ImageCapture(stream.getVideoTracks()[0]);
  }


  // Get an ImageBitmap from the currently selected camera source and
  // display this with a canvas element.
  function grabFrame() {
    imageCapture.grabFrame().then(function(imageBitmap) {
      console.log('Grabbed frame:', imageBitmap);
      canvas.width = imageBitmap.width;
      canvas.height = imageBitmap.height;
      canvas.getContext('2d').drawImage(imageBitmap, 0, 0);
      canvas.classList.remove('u-hidden');
      video.classList.add('u-hidden');
      toggleState();
    }).catch(function(error) {
      console.log('grabFrame() error: ', error);
    });
  }

  function postSelfie() {
    let base64 = canvas.toDataURL("image/jpeg");
    form.querySelector('#selfie_photo').value = base64
    form.submit();
  }

  retakeButton.addEventListener('click', toggleState, false);
  fitButton.addEventListener('click', fitCanvas, false);

  function fitCanvas() {
    let zoomIn = fitButton.querySelector('.c-camera__icon--zoom-in');
    let zoomOut = fitButton.querySelector('.c-camera__icon--zoom-out');

    video.classList.toggle('c-camera__video--fit');
    zoomIn.classList.toggle('u-hidden');
    zoomOut.classList.toggle('u-hidden');
  }

  function toggleState() {
    isSnapped = !isSnapped;

    if (isSnapped) {
      canvas.classList.remove('u-hidden');
      submitButton.classList.remove('u-hidden');
      retakeButton.classList.remove('u-hidden');

      video.classList.add('u-hidden');
      fitButton.classList.add('u-hidden');
      shutterButton.classList.add('u-hidden');

      submitButton.addEventListener('click', postSelfie, false);
    }
    else {
      video.classList.remove('u-hidden');
      fitButton.classList.remove('u-hidden');
      shutterButton.classList.remove('u-hidden');

      canvas.classList.add('u-hidden');
      submitButton.classList.add('u-hidden');
      retakeButton.classList.add('u-hidden');

      submitButton.removeEventListener('click', postSelfie, false);
    }
  }
});
