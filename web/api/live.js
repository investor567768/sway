// Vercel function: asks the Onyx chain for the Sway checker's JSON list,
// so the page reads it from its own address (no browser-to-RPC call needed).
const RPC = "https://rpc.onyx.testnets.gno.land";
const QUERY = "gno.land/r/g18pt48gtsxdrhdveuq7yay2nsacf35gpledwlmg/sway/checker:json";

module.exports = async (req, res) => {
  try {
    const data = encodeURIComponent(Buffer.from(QUERY).toString("base64"));
    const r = await fetch(RPC + '/abci_query?path=%22vm/qrender%22&data=' + data);
    const j = await r.json();
    res.setHeader("Cache-Control", "s-maxage=20, stale-while-revalidate=120");
    res.status(200).json(j);
  } catch (e) {
    res.status(502).json({ error: "chain not reachable" });
  }
};
