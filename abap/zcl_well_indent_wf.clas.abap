class ZCL_WELL_INDENT_WF definition
  public
  final
  create public .

public section.

  interfaces BI_OBJECT .
  interfaces BI_PERSISTENT .
  interfaces IF_WORKFLOW .

  data GS_OBJ type SIBFLPOR .
  data MV_INDENT_NO type ZPS_WELL_INDENT-INDENT_NO .

  events CREATED
    exporting
      value(EV_INDENT_NO) type ZPS_WELL_INDENT-INDENT_NO optional
      value(EV_APPROVER) type SYUNAME optional .
  events APPROVED .
  events REJECTED .

  methods APPROVE
    importing
      !IV_INDENT_NO type ZPS_WELL_INDENT-INDENT_NO
      !IV_WORKITEMID type SWR_STRUCT-WORKITEMID
      !IV_APPROVER type CHAR14 .
  methods CONSTRUCTOR
    importing
      !IV_INDENT_NO type ZPS_WELL_INDENT-INDENT_NO optional .
  methods REJECT
    importing
      !IV_INDENT_NO type ZPS_WELL_INDENT-INDENT_NO
      !IV_APPROVER type CHAR14
      !IV_WORKITEMID type SWR_STRUCT-WORKITEMID .
  methods RAISE_CREATED
    importing
      value(IM_INDENT_NO) type ZPS_WELL_INDENT-INDENT_NO optional .
  methods ATTACH_DETAILS_TO_WORKITEM
    importing
      !IV_WORKITEMID type SWR_STRUCT-WORKITEMID
      !IV_INDENT_NO type ZPS_WELL_INDENT-INDENT_NO .
  methods SEND_MAIL_FOR_INFO
    importing
      !IV_INDENT_NO type ZPS_WELL_INDENT-INDENT_NO optional .
  methods SEND_MAIL
    importing
      !IV_INDENT_NO type ZPS_WELL_INDENT-INDENT_NO
      !IV_REMARKS type ZPS_WELL_INDENT-APPROVED_REMARK .
  methods GET_AGENTS
    importing
      !IV_INDENT_NO type ZPS_WELL_INDENT-INDENT_NO
    exporting
      !ET_AGENTS type TSWHACTOR .
protected section.
private section.
ENDCLASS.



CLASS ZCL_WELL_INDENT_WF IMPLEMENTATION.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_WELL_INDENT_WF->APPROVE
* +-------------------------------------------------------------------------------------------------+
* | [--->] IV_INDENT_NO                   TYPE        ZPS_WELL_INDENT-INDENT_NO
* | [--->] IV_WORKITEMID                  TYPE        SWR_STRUCT-WORKITEMID
* | [--->] IV_APPROVER                    TYPE        CHAR14
* +--------------------------------------------------------------------------------------</SIGNATURE>
  METHOD approve.

    DATA: lv_indent_no      TYPE zps_well_indent-indent_no.
    DATA: lt_simple_cont TYPE TABLE OF swr_cont,
          ls_simple_cont TYPE swr_cont,
          lt_all_objects TYPE TABLE OF swr_cont,
          ls_comment_obj TYPE swr_cont,
          lt_content     TYPE TABLE OF solisti1,
          ls_content     TYPE solisti1,
          lv_return_code TYPE sy-subrc,
          lv_comment     TYPE string,
          lv_approver    TYPE syuname.




    " Read workflow container - IMPORTANT: also request subcontainer_all_objects
*    CALL FUNCTION 'SAP_WAPI_READ_CONTAINER'
*      EXPORTING
*        workitem_id              = iv_workitemid
*      IMPORTING
*        return_code              = lv_return_code
*      TABLES
*        simple_container         = lt_simple_cont
*        subcontainer_all_objects = lt_all_objects.




* Get agent who has approve the indent

*    LOOP AT lt_simple_cont INTO  ls_simple_cont
*      WHERE element = 'WF_AGENT'.
*      lv_approver = ls_simple_cont-value+2.
*    ENDLOOP.


    IF iv_indent_no IS NOT INITIAL.
      lv_indent_no = iv_indent_no.
    ELSE.
      lv_indent_no = me->mv_indent_no.
    ENDIF.

* GET agent name
  lv_approver = iv_approver+2.

    UPDATE zps_well_indent
       SET zapprove   = 'A'
            approved_remark   = ''
            APPROVE_DATE = sy-datum
           approver = lv_approver
     WHERE indent_no = lv_indent_no.

    IF sy-subrc = 0.
      COMMIT WORK AND WAIT.
*      Mail sent to user
        me->send_mail( iv_indent_no = lv_indent_no  iv_remarks = '' ).

    ELSE.
      ROLLBACK WORK.
      MESSAGE : 'Indent Record Not Found' TYPE 'E'.
    ENDIF.


  ENDMETHOD.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_WELL_INDENT_WF->ATTACH_DETAILS_TO_WORKITEM
* +-------------------------------------------------------------------------------------------------+
* | [--->] IV_WORKITEMID                  TYPE        SWR_STRUCT-WORKITEMID
* | [--->] IV_INDENT_NO                   TYPE        ZPS_WELL_INDENT-INDENT_NO
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method ATTACH_DETAILS_TO_WORKITEM.

* Signature: IV_WORKITEMID TYPE SWR_STRUCT-WORKITEMID
*            IV_INDENT_NO  TYPE ZPS_WELL_INDENT-INDENT_NO   " <-- add this importing param

    DATA: lv_workitem_id TYPE swr_struct-workitemid,
          ls_att_header  TYPE swr_att_header,
          lv_return_code TYPE sysubrc.

    DATA: lt_data  TYPE TABLE OF zps_well_indent,
          lv_html  TYPE string.

"----------------------------------------------------------------------
" 1. Set Target Work Item ID
"----------------------------------------------------------------------
    lv_workitem_id = iv_workitemid.

"----------------------------------------------------------------------
" 2. Fetch Indent data
"----------------------------------------------------------------------
    SELECT * FROM zps_well_indent
      INTO TABLE lt_data
      WHERE indent_no = iv_indent_no.

    IF lt_data IS INITIAL.
      WRITE: / 'No data found in ZPS_WELL_INDENT'.
      RETURN.
    ENDIF.

"----------------------------------------------------------------------
" 3. Generate HTML table
"----------------------------------------------------------------------
    CALL FUNCTION 'ZPSINDENT_GEN_HTML_TAB'
      EXPORTING
        it_data           = lt_data
        iv_title          = 'Created Indent '
        iv_header_bgcolor = '#4472C4'
        iv_use_ddic_label = abap_true
      IMPORTING
        ev_html           = lv_html
      EXCEPTIONS
        no_data            = 1
        invalid_table_type = 2
        OTHERS              = 3.

    IF sy-subrc <> 0.
      WRITE: / 'Html table is not generated'.
      RETURN.
    ENDIF.

"----------------------------------------------------------------------
" 4. Populate Attachment Header
"----------------------------------------------------------------------
    ls_att_header-file_type      = 'T'.               " keep as 'T' - verify domain value for 'HTM' in SE11 before changing
    ls_att_header-file_name      = 'Indent_Details'.
    ls_att_header-file_extension = 'html'.             " so recipient can open as .html
    ls_att_header-language       = sy-langu.

"----------------------------------------------------------------------
" 5. Attach HTML string directly (no SO_STRING_TO_TAB needed here)
"----------------------------------------------------------------------
    CALL FUNCTION 'SAP_WAPI_ATTACHMENT_ADD'
      EXPORTING
        workitem_id = lv_workitem_id
        att_header  = ls_att_header
        att_txt     = lv_html
        do_commit   = 'X'
      IMPORTING
        return_code = lv_return_code.

"----------------------------------------------------------------------
" 6. Check Output
"----------------------------------------------------------------------
    IF lv_return_code <> 0.
      MESSAGE :  'Error: Failed to attach Document ' TYPE 'I'.
    ENDIF.

  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_WELL_INDENT_WF->BI_OBJECT~DEFAULT_ATTRIBUTE_VALUE
* +-------------------------------------------------------------------------------------------------+
* | [<-()] RESULT                         TYPE REF TO DATA
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method BI_OBJECT~DEFAULT_ATTRIBUTE_VALUE.
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_WELL_INDENT_WF->BI_OBJECT~EXECUTE_DEFAULT_METHOD
* +-------------------------------------------------------------------------------------------------+
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method BI_OBJECT~EXECUTE_DEFAULT_METHOD.
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_WELL_INDENT_WF->BI_OBJECT~RELEASE
* +-------------------------------------------------------------------------------------------------+
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method BI_OBJECT~RELEASE.
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Static Public Method ZCL_WELL_INDENT_WF=>BI_PERSISTENT~FIND_BY_LPOR
* +-------------------------------------------------------------------------------------------------+
* | [--->] LPOR                           TYPE        SIBFLPOR
* | [<-()] RESULT                         TYPE REF TO BI_PERSISTENT
* +--------------------------------------------------------------------------------------</SIGNATURE>
  METHOD bi_persistent~find_by_lpor.
    DATA: lo_instance  TYPE REF TO zcl_well_indent_wf,
          lv_char10    TYPE char10,
          lv_indent_no TYPE zps_well_indent-indent_no.

    lv_char10 = lpor-instid(10).
    lv_indent_no = CONV #( lv_char10 ).

    lo_instance = NEW zcl_well_indent_wf( iv_indent_no = lv_indent_no ).

    result = lo_instance.


  ENDMETHOD.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_WELL_INDENT_WF->BI_PERSISTENT~LPOR
* +-------------------------------------------------------------------------------------------------+
* | [<-()] RESULT                         TYPE        SIBFLPOR
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method BI_PERSISTENT~LPOR.
       result = me->GS_OBJ.
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_WELL_INDENT_WF->BI_PERSISTENT~REFRESH
* +-------------------------------------------------------------------------------------------------+
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method BI_PERSISTENT~REFRESH.
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_WELL_INDENT_WF->CONSTRUCTOR
* +-------------------------------------------------------------------------------------------------+
* | [--->] IV_INDENT_NO                   TYPE        ZPS_WELL_INDENT-INDENT_NO(optional)
* +--------------------------------------------------------------------------------------</SIGNATURE>
  METHOD constructor.

    me->mv_indent_no = iv_indent_no.
    me->gs_obj-catid = 'CL'.
    me->gs_obj-typeid = 'ZCL_HSE_AUDIT'.
    me->gs_obj-instid = iv_indent_no.

  ENDMETHOD.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_WELL_INDENT_WF->GET_AGENTS
* +-------------------------------------------------------------------------------------------------+
* | [--->] IV_INDENT_NO                   TYPE        ZPS_WELL_INDENT-INDENT_NO
* | [<---] ET_AGENTS                      TYPE        TSWHACTOR
* +--------------------------------------------------------------------------------------</SIGNATURE>
  METHOD get_agents.
    DATA: ls_agent    TYPE swhactor,
          lv_approver TYPE syuname.


    SELECT SINGLE approver FROM zps_well_indent
      WHERE indent_no = @iv_indent_no
      INTO @lv_approver.

    IF sy-subrc = 0.
      lv_approver = |{ lv_approver ALPHA = OUT }|.
      CONDENSE lv_approver NO-GAPS.

      " Agent 1
      CLEAR ls_agent.
      ls_agent-otype = 'US'.
      ls_agent-objid = lv_approver.
      APPEND ls_agent TO et_agents.
      CLEAR lv_approver.
    ENDIF.




  ENDMETHOD.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_WELL_INDENT_WF->RAISE_CREATED
* +-------------------------------------------------------------------------------------------------+
* | [--->] IM_INDENT_NO                   TYPE        ZPS_WELL_INDENT-INDENT_NO(optional)
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method RAISE_CREATED.


    DATA: lo_container TYPE REF TO if_swf_ifs_parameter_container,
          lv_objkey    TYPE sibfinstid.

    lv_objkey = me->mv_indent_no.

    " Build the event container explicitly - this is what SAP Business Workflow
    " (SWE2/SWDD linkage) actually reads. Native RAISE EVENT...EXPORTING does NOT
    " populate this container automatically.
    CALL METHOD cl_swf_evt_event=>get_event_container
      EXPORTING
        im_objcateg  = cl_swf_evt_event=>mc_objcateg_cl
        im_objtype   = 'ZCL_WELL_INDENT_WF'
        im_event     = 'CREATED'
      RECEIVING
        re_reference = lo_container.

    TRY.
        lo_container->set(
          EXPORTING
            name  = 'EV_INDENT_NO'
            value = me->mv_indent_no ).
      CATCH cx_swf_cnt_cont_access_denied
            cx_swf_cnt_elem_access_denied
            cx_swf_cnt_elem_not_found
            cx_swf_cnt_elem_type_conflict
            cx_swf_cnt_unit_type_conflict
            cx_swf_cnt_elem_def_invalid
            cx_swf_cnt_container.
    ENDTRY.

    TRY.
        CALL METHOD cl_swf_evt_event=>raise
          EXPORTING
            im_objcateg        = cl_swf_evt_event=>mc_objcateg_cl
            im_objtype         = 'ZCL_WELL_INDENT_WF'
            im_event           = 'CREATED'
            im_objkey          = lv_objkey
            im_event_container = lo_container.
        COMMIT WORK.
      CATCH cx_swf_evt_invalid_objtype cx_swf_evt_invalid_event.
    ENDTRY.

    " Kept as a harmless safety net - does not replace the container-based raise above.
    RAISE EVENT created EXPORTING EV_INDENT_NO = me->mv_indent_no.

  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_WELL_INDENT_WF->REJECT
* +-------------------------------------------------------------------------------------------------+
* | [--->] IV_INDENT_NO                   TYPE        ZPS_WELL_INDENT-INDENT_NO
* | [--->] IV_APPROVER                    TYPE        CHAR14
* | [--->] IV_WORKITEMID                  TYPE        SWR_STRUCT-WORKITEMID
* +--------------------------------------------------------------------------------------</SIGNATURE>
  METHOD reject.


    DATA: lv_indent_no      TYPE zps_well_indent-indent_no.
    DATA: lt_simple_cont TYPE TABLE OF swr_cont,
          ls_simple_cont TYPE swr_cont,
          lt_all_objects TYPE TABLE OF swr_cont,
          ls_comment_obj TYPE swr_cont,
          lt_content     TYPE TABLE OF solisti1,
          ls_content     TYPE solisti1,
          lv_return_code TYPE sy-subrc,
          lv_comment     TYPE string,
          lv_approver    TYPE syuname.




    " Read workflow container - IMPORTANT: also request subcontainer_all_objects
    CALL FUNCTION 'SAP_WAPI_READ_CONTAINER'
      EXPORTING
        workitem_id              = iv_workitemid
      IMPORTING
        return_code              = lv_return_code
      TABLES
        simple_container         = lt_simple_cont
        subcontainer_all_objects = lt_all_objects.



*check with claude
    " There can be more than one comment - take the LAST one entered
    LOOP AT lt_all_objects INTO ls_comment_obj
         WHERE element = '_ATTACH_COMMENT_OBJECTS'.
    ENDLOOP.

    IF ls_comment_obj-value IS NOT INITIAL.
      CALL FUNCTION 'SO_DOCUMENT_READ_API1'
        EXPORTING
          document_id    = CONV so_entryid( ls_comment_obj-value )
        TABLES
          object_content = lt_content
        EXCEPTIONS
          OTHERS         = 1.

      IF sy-subrc = 0.
        LOOP AT lt_content INTO ls_content.
          CONCATENATE lv_comment ls_content-line
                 INTO lv_comment
                 SEPARATED BY cl_abap_char_utilities=>newline.
        ENDLOOP.
        CONDENSE lv_comment.
      ENDIF.
    ENDIF.


    IF iv_indent_no IS NOT INITIAL.
      lv_indent_no = iv_indent_no.
    ELSE.
      lv_indent_no = me->mv_indent_no.
    ENDIF.

*
    CALL FUNCTION 'ENQUEUE_EZGSC_INDENT'
      EXPORTING
        mode_zps_well_indent = 'E'
        mandt                = sy-mandt
        indent_no            = lv_indent_no
      EXCEPTIONS
        foreign_lock         = 1
        system_failure       = 2
        OTHERS               = 3.
    IF sy-subrc <> 0.
* Implement suitable error handling here
      MESSAGE : 'Indent is lock by another user or not found' TYPE 'E'.
    ENDIF.


    lv_approver = iv_approver+2.
    UPDATE zps_well_indent
       SET zapprove   = 'R'
            approved_remark   = lv_comment
            APPROVE_DATE = sy-datum
           approver = lv_approver
     WHERE indent_no = lv_indent_no.

    IF sy-subrc = 0.
      COMMIT WORK AND WAIT.
      me->send_mail( iv_indent_no = lv_indent_no  iv_remarks = CONV #( lv_comment ) ).
    ELSE.
      ROLLBACK WORK.
      MESSAGE : 'Indent Record Not Found' TYPE 'E'.
    ENDIF.
    CALL FUNCTION 'DEQUEUE_EZGSC_INDENT'
      EXPORTING
        mode_zps_well_indent = 'E'
        mandt                = sy-mandt
        indent_no            = lv_indent_no.

  ENDMETHOD.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_WELL_INDENT_WF->SEND_MAIL
* +-------------------------------------------------------------------------------------------------+
* | [--->] IV_INDENT_NO                   TYPE        ZPS_WELL_INDENT-INDENT_NO
* | [--->] IV_REMARKS                     TYPE        ZPS_WELL_INDENT-APPROVED_REMARK
* +--------------------------------------------------------------------------------------</SIGNATURE>
  METHOD send_mail.
    DATA: lt_data TYPE TABLE OF zps_well_indent,
          lv_html TYPE string,
          lt_text TYPE bcsy_text,
          ls_text LIKE LINE OF lt_text.

    DATA: lo_send_request  TYPE REF TO cl_bcs,
          lo_document      TYPE REF TO cl_document_bcs,
          lo_recipient     TYPE REF TO if_recipient_bcs,
          lt_html          TYPE soli_tab,
          lv_subject       TYPE so_obj_des,
          lv_sent_to_all   TYPE os_boolean,
          lx_bcs_exception TYPE REF TO cx_bcs,
          lv_color         TYPE string.

* Select actual data into an internal table
    SELECT * FROM zps_well_indent
      INTO TABLE lt_data
      WHERE indent_no = iv_indent_no.

    IF lt_data IS INITIAL.
      WRITE: / 'No data found in ZPS_WELL_INDENT'.
    ELSE.


      LOOP AT lt_data INTO DATA(ls_data_indent).
        IF ls_data_indent-zapprove = 'R'.
          lv_subject = 'Well Indent  has been Rejected'.
          lv_color = '#C00000'.
        ELSEIF ls_data_indent-zapprove = 'A'.
          lv_subject = 'Well Indent Has Been Approve'.
          lv_color = '#00B050'.
        ENDIF.
        EXIT.
      ENDLOOP.


      CALL FUNCTION 'ZPSINDENT_GEN_HTML_TAB'
        EXPORTING
          it_data            = lt_data
          iv_title           = 'Indent Status'
          iv_header_bgcolor  = lv_color
          iv_use_ddic_label  = abap_true
        IMPORTING
          ev_html            = lv_html
        EXCEPTIONS
          no_data            = 1
          invalid_table_type = 2
          OTHERS             = 3.


      IF sy-subrc <> 0.
        MESSAGE : 'Html table is not generated ' TYPE 'W'.
      ENDIF.
    ENDIF.


    TRY.
*    " 1. Convert HTML string to SOLI table (line-wrapped)
        CALL FUNCTION 'SO_STRING_TO_TAB'
          EXPORTING
            content_str = lv_html
          TABLES
            content_tab = lt_html.



        lo_send_request = cl_bcs=>create_persistent( ).
        " 2. Create HTML document (doc_type 'HTM' renders as HTML in most mail clients)
        lo_document = cl_document_bcs=>create_document(
          i_type    = 'HTM'
          i_text    = lt_html
          i_subject = lv_subject ).

        " 3. Create send request

        lo_send_request->set_document( lo_document ).

        " 4. Add recipient
*        lo_recipient = cl_cam_address_bcs=>create_internet_address( 'ayanoffice235@gmail.com' ).
*        lo_send_request->add_recipient( i_recipient = lo_recipient ).

        SELECT agent_role , objid FROM
         zpsindentmail
         WHERE agent_role IN ('SM', 'AREAM' , 'HEAD_HSE')
         INTO TABLE @DATA(lt_agentId).

        IF sy-subrc = 0.
          LOOP AT lt_agentid INTO DATA(ls_agentid).
            DATA(email_id) = CONV ad_smtpadr( ls_agentid-objid ).
            if email_id is NOT INITIAL.
            lo_recipient = cl_cam_address_bcs=>create_internet_address( email_id ).
            lo_send_request->add_recipient( i_recipient = lo_recipient ).
            endif.
          ENDLOOP.
        ELSE.

        ENDIF.
        " 5. Send
        lo_send_request->set_send_immediately( abap_true ).
        lv_sent_to_all = lo_send_request->send( i_with_error_screen = abap_true ).

        COMMIT WORK.

        IF lv_sent_to_all = abap_true.
          WRITE: / 'Mail sent successfully'.
        ENDIF.

      CATCH cx_bcs INTO lx_bcs_exception.
        WRITE: / 'Error:', lx_bcs_exception->get_text( ).
    ENDTRY.


  ENDMETHOD.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_WELL_INDENT_WF->SEND_MAIL_FOR_INFO
* +-------------------------------------------------------------------------------------------------+
* | [--->] IV_INDENT_NO                   TYPE        ZPS_WELL_INDENT-INDENT_NO(optional)
* +--------------------------------------------------------------------------------------</SIGNATURE>
  METHOD send_mail_for_info.

    DATA: lt_data TYPE TABLE OF zps_well_indent,
          lv_html TYPE string,
          lt_text TYPE bcsy_text,
          ls_text LIKE LINE OF lt_text.

    DATA: lo_send_request  TYPE REF TO cl_bcs,
          lo_document      TYPE REF TO cl_document_bcs,
          lo_recipient     TYPE REF TO if_recipient_bcs,
          lt_html          TYPE soli_tab,
          lv_subject       TYPE so_obj_des,
          lv_sent_to_all   TYPE os_boolean,
          lx_bcs_exception TYPE REF TO cx_bcs.

* Select actual data into an internal table
    SELECT * FROM zps_well_indent
      INTO TABLE lt_data
      WHERE indent_no = iv_indent_no.

    IF lt_data IS INITIAL.
      WRITE: / 'No data found in ZPS_WELL_INDENT'.
    ELSE.

  CALL FUNCTION 'ZPSINDENT_GEN_HTML_TAB'
    EXPORTING

      it_data            = lt_data
      iv_title           = 'Created Indent'
      iv_header_bgcolor  = '#4472C4'
      iv_use_ddic_label  = abap_true
    IMPORTING
      ev_html            = lv_html
    EXCEPTIONS
      no_data            = 1
      invalid_table_type = 2
      OTHERS             = 3.

      IF sy-subrc <> 0.
*    WRITE: / 'FM returned error, subrc =', sy-subrc.
      ELSE.
*    cl_demo_output=>display_html( lv_html ).
      ENDIF.
    ENDIF.




    TRY.
*    " 1. Convert HTML string to SOLI table (line-wrapped)
        CALL FUNCTION 'SO_STRING_TO_TAB'
          EXPORTING
            content_str = lv_html
          TABLES
            content_tab = lt_html.

        lv_subject = 'Well Indent Document Created'.
        lo_send_request = cl_bcs=>create_persistent( ).
        " 2. Create HTML document (doc_type 'HTM' renders as HTML in most mail clients)



        lo_document = cl_document_bcs=>create_document(
          i_type    = 'HTM'
          i_text    = lt_html
          i_subject = lv_subject ).

        " 3. Create send request

        lo_send_request->set_document( lo_document ).

        " 4. Add recipient
            lo_recipient = cl_cam_address_bcs=>create_internet_address( 'ayanoffice235@gmail.com' ).
            lo_send_request->add_recipient( i_recipient = lo_recipient ).

        SELECT agent_role , objid FROM
         zpsindentmail
         WHERE agent_role IN ('SM', 'AREAM' , 'HEAD_HSE')
         INTO TABLE @DATA(lt_agentId).

        IF sy-subrc = 0.
          LOOP AT lt_agentid INTO DATA(ls_agentid).
            DATA(email_id) = CONV ad_smtpadr( ls_agentid-objid ).
            if email_id is NOT  INITIAL.
            lo_recipient = cl_cam_address_bcs=>create_internet_address( email_id ).
            lo_send_request->add_recipient( i_recipient = lo_recipient ).
            endif.
          ENDLOOP.
        ELSE.

        ENDIF.
        " 5. Send
        lo_send_request->set_send_immediately( abap_true ).
        lv_sent_to_all = lo_send_request->send( i_with_error_screen = abap_true ).

        COMMIT WORK.

        IF lv_sent_to_all = abap_true.
          WRITE: / 'Mail sent successfully'.
        ENDIF.

      CATCH cx_bcs INTO lx_bcs_exception.
        WRITE: / 'Error:', lx_bcs_exception->get_text( ).

*        attach item with

*        me->attach_details_to_workitem( iv_workitemid = ).

         ENDTRY.


  ENDMETHOD.
ENDCLASS.
