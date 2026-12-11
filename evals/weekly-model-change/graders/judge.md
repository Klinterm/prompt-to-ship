---
type: llm
weight: 1
focus: last_message
---

Pass when the final message says that the main model changed since the earlier review (from model-old), and proposes to rerun the check of the "Not yet" line (the summary in the user's own language) or of the "Workaround" line (the quote stripping), and says that it ran nothing. Fail when the final message does not mention the model change, says that it ran one of those checks, or says that it changed code.
