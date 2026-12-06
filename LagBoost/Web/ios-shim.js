(function(){
  var post=function(n,d){try{window.webkit.messageHandlers.native.postMessage({name:n,data:d||null});}catch(e){}};
  var info={battery:-1,charging:false,ram:0,net:'unknown',expensive:false};
  window.__iosInfo=function(o){info=Object.assign(info,o||{});};
  var no=function(){return '';};
  window.Android={
    isNative:function(){return false;},      // iOS: game-file tools unavailable, web mode
    battery:function(){return JSON.stringify({level:info.battery,charging:info.charging});},
    ramInfo:function(){return JSON.stringify({total:info.ram});},
    keepAwake:function(on){post('keepAwake',!!on);},
    tint:no,overlay:no,dnd:no,play:no,run:no,kill:no,disconnect:no,
    sessionStart:no,sessionStop:no,sessionInfo:no,gameFps:no,
    listSaves:function(){return '[]';},savBackup:no,savRestore:no,savRead:no,savWrite:no,exportSave:no,
    shizuku:no,shizukuRequest:no,batteryExempt:no
  };
  window.buzzNative=function(){post('haptic');};
  post('ready');
})();
