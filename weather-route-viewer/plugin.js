// Only for AvNav versions before plugin.mjs was supported - newer ones load
// plugin.mjs directly and ignore this file.
import("./plugin.mjs").then((module)=>module.default(avnav.api));
