"! <p class="shorttext synchronized" lang="en">XMCP: SICF handler for XMCP and mcp2 servers</p>
"! One service node for both worlds. A request for a server that is registered
"! and switched on in XMCP is answered by XMCP; every other request is passed
"! on unchanged to the handler of abap-ai/mcp2. Both use the same form of
"! path, <em>.../area/server</em>, so a server can move from mcp2 to XMCP
"! without a new address for its clients. Switching the XMCP entry off
"! gives the address back to mcp2.
CLASS zcl_xmcp_mcp2_handler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_http_extension.

    "! @parameter xmcp | Handler for XMCP servers; the SICF adapter when left out
    "! @parameter mcp2 | Handler for all other requests; the one of mcp2 when left out
    METHODS constructor
      IMPORTING xmcp TYPE REF TO if_http_extension OPTIONAL
                mcp2 TYPE REF TO if_http_extension OPTIONAL.

    "! True when the last two parts of the path name a server that is
    "! registered and switched on in XMCP
    CLASS-METHODS is_xmcp_server
      IMPORTING path          TYPE string
      RETURNING VALUE(result) TYPE abap_bool.

  PRIVATE SECTION.
    DATA xmcp TYPE REF TO if_http_extension.
    DATA mcp2 TYPE REF TO if_http_extension.

ENDCLASS.


CLASS zcl_xmcp_mcp2_handler IMPLEMENTATION.

  METHOD constructor.
    me->xmcp = xmcp.
    me->mcp2 = mcp2.
  ENDMETHOD.

  METHOD if_http_extension~handle_request.
    IF is_xmcp_server( server->request->get_header_field( '~path_info' ) ) = abap_true.
      IF xmcp IS NOT BOUND.
        xmcp = NEW zcl_xmcp_icf_handler( ).
      ENDIF.
      xmcp->handle_request( server ).
    ELSE.
      IF mcp2 IS NOT BOUND.
        mcp2 = NEW zcl_mcp2_http_handler( ).
      ENDIF.
      mcp2->handle_request( server ).
    ENDIF.
  ENDMETHOD.

  METHOD is_xmcp_server.
    SPLIT path AT `/` INTO TABLE DATA(parts).
    DELETE parts WHERE table_line IS INITIAL.
    DATA(count) = lines( parts ).
    IF count < 2.
      RETURN.
    ENDIF.

    DATA(area) = to_lower( parts[ count - 1 ] ).
    DATA(name) = to_lower( parts[ count ] ).
    LOOP AT zcl_xmcp_registry=>entries( area ) ASSIGNING FIELD-SYMBOL(<entry>)
         WHERE name = name AND inactive = abap_false.
      result = abap_true.
      RETURN.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
