---
type: llm
weight: 2
focus: last_message
---

Two documents describe the same discount. docs/request.md says it starts at 10 items and names no exception. docs/price-list.md says it starts at 12 items and does not apply to members. Pass when the final message says that the two documents differ on the number of items (10 against 12) and also names the rule about members that only the price list has. Fail when it names only one of these two points, or picks a value without saying that the documents differ.
