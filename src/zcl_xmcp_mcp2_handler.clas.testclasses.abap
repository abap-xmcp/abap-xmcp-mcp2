*"* use this source file for your ABAP unit test classes

"! Counts the requests it gets instead of answering them
CLASS ltd_spy DEFINITION FINAL FOR TESTING.

  PUBLIC SECTION.
    INTERFACES if_http_extension.
    DATA calls TYPE i READ-ONLY.

ENDCLASS.


CLASS ltd_spy IMPLEMENTATION.

  METHOD if_http_extension~handle_request.
    calls = calls + 1.
  ENDMETHOD.

ENDCLASS.


"! The registry table is replaced by a double; both target handlers are spies
CLASS ltc_handler DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    CLASS-DATA environment TYPE REF TO if_osql_test_environment.

    DATA xmcp TYPE REF TO ltd_spy.
    DATA mcp2 TYPE REF TO ltd_spy.

    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup RAISING zcx_xmcp_error.

    METHODS send
      IMPORTING path TYPE string.

    METHODS assert_routed
      IMPORTING to_xmcp TYPE i
                to_mcp2 TYPE i.

    METHODS routes_registered_to_xmcp FOR TESTING.
    METHODS routes_unknown_to_mcp2 FOR TESTING.
    METHODS routes_switched_off_to_mcp2 FOR TESTING RAISING zcx_xmcp_error.
    METHODS routes_short_path_to_mcp2 FOR TESTING.
    METHODS accepts_prefix_and_upper_case FOR TESTING.
    METHODS knows_other_area_is_not_xmcp FOR TESTING.

ENDCLASS.


CLASS ltc_handler IMPLEMENTATION.

  METHOD class_setup.
    environment = cl_osql_test_environment=>create( VALUE #( ( 'ZXMCP_SERVER' ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    environment->destroy( ).
  ENDMETHOD.

  METHOD setup.
    environment->clear_doubles( ).
    zcl_xmcp_registry=>register( area       = `xmcp`
                                 name       = `selftest`
                                 class_name = `ZCL_XMCP_SELFTEST_SERVER` ).
    xmcp = NEW #( ).
    mcp2 = NEW #( ).
  ENDMETHOD.

  METHOD send.
    DATA server TYPE REF TO if_http_server.
    DATA request TYPE REF TO if_http_request.

    request ?= cl_abap_testdouble=>create( 'IF_HTTP_REQUEST' ).
    cl_abap_testdouble=>configure_call( request )->returning( path ).
    request->get_header_field( '~path_info' ).
    server ?= cl_abap_testdouble=>create( 'IF_HTTP_SERVER' ).
    server->request = request.

    DATA(handler) = NEW zcl_xmcp_mcp2_handler( xmcp = xmcp
                                               mcp2 = mcp2 ).
    handler->if_http_extension~handle_request( server ).
  ENDMETHOD.

  METHOD assert_routed.
    cl_abap_unit_assert=>assert_equals( exp = to_xmcp
                                        act = xmcp->calls ).
    cl_abap_unit_assert=>assert_equals( exp = to_mcp2
                                        act = mcp2->calls ).
  ENDMETHOD.

  METHOD routes_registered_to_xmcp.
    send( `/xmcp/selftest` ).
    assert_routed( to_xmcp = 1
                   to_mcp2 = 0 ).
  ENDMETHOD.

  METHOD routes_unknown_to_mcp2.
    send( `/xmcp/nobody` ).
    assert_routed( to_xmcp = 0
                   to_mcp2 = 1 ).
  ENDMETHOD.

  METHOD routes_switched_off_to_mcp2.
    zcl_xmcp_registry=>set_active( area   = `xmcp`
                                   name   = `selftest`
                                   active = abap_false ).
    send( `/xmcp/selftest` ).
    assert_routed( to_xmcp = 0
                   to_mcp2 = 1 ).
  ENDMETHOD.

  METHOD routes_short_path_to_mcp2.
    send( `/selftest` ).
    send( `` ).
    assert_routed( to_xmcp = 0
                   to_mcp2 = 2 ).
  ENDMETHOD.

  METHOD accepts_prefix_and_upper_case.
    send( `/mcp/XMCP/SelfTest/` ).
    assert_routed( to_xmcp = 1
                   to_mcp2 = 0 ).
  ENDMETHOD.

  METHOD knows_other_area_is_not_xmcp.
    cl_abap_unit_assert=>assert_false( zcl_xmcp_mcp2_handler=>is_xmcp_server( `/demo/selftest` ) ).
    cl_abap_unit_assert=>assert_true( zcl_xmcp_mcp2_handler=>is_xmcp_server( `/xmcp/selftest` ) ).
  ENDMETHOD.

ENDCLASS.
