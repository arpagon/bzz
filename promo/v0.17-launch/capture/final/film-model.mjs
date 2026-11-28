// REHEARSAL STAND-IN, NOT A MODEL. bzz v0.17 launch film, gate 1, lines 6 and 7.
//
// Loaded by bzz's real Pi Durable agent host when BZZ_AGENT_HOST_SCRIPTED_MODEL
// names this file, as agent-host/test/support/scripted-model.mjs is in the
// scenario suite. Unlike that one it needs no `do: [...]` line in the person's
// message, so the mention on screen is only what a person would type:
//   "what is 17 times 23?"            -> it answers 391 in the thread
//   "run ./test.sh in /mnt/site ..."  -> it asks to run ./test.sh in the folder
//                                        granted as `site` (bzz asks You), then
//                                        reports what the command printed
// Its words are fixed here; no model wrote them. The final takes of lines 6
// and 7 use a real model with the owner's own sign-in (GATE-1.md).
const textOf = (message) => (typeof message.content === "string" ? message.content : message.content.map((part) => part.text ?? "").join(""));

export default async function respond(context, { call, message }) {
	const messages = context.messages;
	const lastUser = messages.findLastIndex((entry) => entry.role === "user");
	const asked = textOf(messages[lastUser]);
	const done = messages.slice(lastUser + 1).filter((entry) => entry.role === "assistant").length;
	let steps;
	if (/17 times 23/i.test(asked)) {
		steps = [() => call("buzz_send", { text: "17 × 23 = 391.", final: true })];
	} else if (/test\.sh/.test(asked)) {
		steps = [
			() => call("run", { folder: "site", command: "./test.sh" }),
			() => {
				const result = messages.findLast((entry) => entry.role === "toolResult");
				const out = result ? textOf(result) : "";
				const passed = /3 checks passed/.test(out);
				return call("buzz_send", { text: passed ? "Ran ./test.sh: links, spelling and build are ok. 3 checks passed." : `Ran ./test.sh: ${out.slice(0, 200)}`, final: true });
			},
		];
	} else {
		steps = [() => call("buzz_send", { text: "Rehearsal stand-in: I only know the film's two questions.", final: true })];
	}
	return done < steps.length ? steps[done]() : message("done");
}
