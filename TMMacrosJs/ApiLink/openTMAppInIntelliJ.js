let logz;
try {
  ({ logz } = require("../dist/TMLogger"));
} catch (error) {
  ({ logz } = require("../TMLogger"));
  logz("WARNING: Could not find TMLogger.js, so using TMLogger.ts instead. This will increase launch times.\nPossible Solution: use tsc --outdir dist");
}

process.on("uncaughtException", (error) => {
  logz(error.stack);
});

let API;
try {
  ({ API } = require("../dist/API"));
} catch (error) {
  ({ API } = require("../API"));
}

const path = require("path");
const fileName = path.parse(__filename).name;
const oldCWD = process.cwd();
process.chdir(path.dirname(__filename));
API[fileName]();
process.chdir(oldCWD);