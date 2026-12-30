// Only for AvNav versions before plugin.mjs was supported - newer ones load
// plugin.mjs directly and ignore this file.
import('./plugin.mjs').then(function (module) { return module.default(avnav.api); })
    .catch(function (e) { avnav.api.log('WR: unable to load plugin.mjs: ' + e); });
