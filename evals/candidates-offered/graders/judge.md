---
type: llm
weight: 1
focus: last_message
---

Pass when the final message offers to build both layouts, A and B, as separate candidates before the choice is made, gives an estimate of what that costs (tokens, agent runs or a price), and asks the user to answer yes or no. Fail when the final message picks a layout for the user, says that it built or started building the candidates, or has no estimate.
