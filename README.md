# abap-xmcp-mcp2

Package `ZXMCP_MCP2` of **XMCP**, a framework for writing
[Model Context Protocol](https://modelcontextprotocol.io) servers in ABAP
(MCP revision `2026-07-28`).

An optional bridge for systems that also run [abap-ai/mcp2](https://github.com/abap-ai/mcp2):
one SICF handler, `ZCL_XMCP_MCP2_HANDLER`, serves the XMCP servers and passes all other
requests on to mcp2.

Standard ABAP. Needs `abap-xmcp-core`, `abap-xmcp-icf` and mcp2.

## Main repository

Overview of all packages and the order of installation:
[abap-xmcp-core](https://github.com/abap-xmcp/abap-xmcp-core).

## Status

Early development; names and interfaces can still change.
No licence has been chosen yet.
