// Runs src/Main.elm's endpoint calls, in order, against `acadia serve` on
// this port: node run.cjs 9178
const { Elm } = require("./elm.cjs");

const url = `http://localhost:${process.argv[2]}/_endpoints`;
const app = Elm.Main.init();

app.ports.send.subscribe(async ({ body }) => {
  const response = await fetch(url, {
    method: "POST",
    headers: { "content-type": "application/octet-stream" },
    body: Buffer.from(body, "base64"),
  });
  const answer = Buffer.from(await response.arrayBuffer()).toString("base64");
  app.ports.receive.send({ status: response.status, body: answer });
});
