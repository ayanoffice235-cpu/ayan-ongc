*&---------------------------------------------------------------------*
*& Report  ZPS_INDENT_DASHBOARD
*&---------------------------------------------------------------------*
*& Full process dashboard - where is my indent stuck?
*&
*&   1 Well indent        ZPS_WELL_INDENT   draft -> approval -> approved
*&   2 MDT setup          ZPSCIVILMEMBER    MDT head -> members
*&   3 Civil indent       ZPSCIVILINDENT    draft -> 7 MDT sign-offs -> approval
*&   4 WOJ plan           ZPS_WOJ_PLAN      draft -> approval -> approved
*&   5 Fully approved / completed
*&
*& For every indent the report shows the current step, WITH WHOM it is
*& pending, SINCE WHEN (days) and the approval path at a glance.
*& Double click on a row = full journey of that indent.
*&
*& Assumptions (each one is isolated in BUILD_OUTPUT, change there):
*&  - Status codes of all three approval tables: D draft, S submitted,
*&    A approved, R rejected (same data element ZAPSTATUS)
*&  - Civil indent needs a final approval only when APPROVER is filled;
*&    otherwise 7/7 MDT sign-offs complete the civil indent
*&  - WOJ plan is completed when JOB_DETAIL_SUMM is filled
*&  - "Since" dates: submit date = LAEDA (last change) of the document
*&---------------------------------------------------------------------*
REPORT zps_indent_dashboard.

TABLES: zps_well_indent.

*----------------------------------------------------------------------*
* Constants
*----------------------------------------------------------------------*
CONSTANTS:
  gc_ph_all   TYPE char12 VALUE 'ALL',
  gc_ph_wi    TYPE char12 VALUE 'WELL_INDENT',
  gc_ph_mdt   TYPE char12 VALUE 'MDT_SETUP',
  gc_ph_ci    TYPE char12 VALUE 'CIVIL_INDENT',
  gc_ph_woj   TYPE char12 VALUE 'WOJ_PLAN',
  gc_ph_appr  TYPE char12 VALUE 'FULLY_APPR',
  gc_ph_done  TYPE char12 VALUE 'COMPLETED',
  gc_mdt_roles TYPE i VALUE 7,
  gc_icon_green  TYPE icon_d VALUE '@08@',
  gc_icon_yellow TYPE icon_d VALUE '@09@',
  gc_icon_red    TYPE icon_d VALUE '@0A@',
* X = a user sees only the company code of his personnel number (PA0001).
* SPACE = display open for all company codes (same as Display in the
* Well Indent module pool).
  gc_own_bukrs_only TYPE abap_bool VALUE abap_false,
* X = at the end of the journey popup also list all persons of
* ZPSINDENTMAIL (to check which AGENT_ROLE texts exist). SPACE = hide.
  gc_show_mail_list TYPE abap_bool VALUE abap_true.

*----------------------------------------------------------------------*
* Types
*----------------------------------------------------------------------*
TYPES:
  BEGIN OF ty_wi,
    indent_no    TYPE zps_well_indent-indent_no,
    geo_wellno   TYPE zps_well_indent-geo_wellno,
    bukrs        TYPE zps_well_indent-bukrs,
    asset        TYPE zps_well_indent-asset,
    zapprove     TYPE zps_well_indent-zapprove,
    approver     TYPE zps_well_indent-approver,
    approve_date TYPE zps_well_indent-approve_date,
    cdate        TYPE zps_well_indent-cdate,
    cname        TYPE zps_well_indent-cname,
    laeda        TYPE zps_well_indent-laeda,
  END OF ty_wi,
  ty_t_wi TYPE STANDARD TABLE OF ty_wi WITH DEFAULT KEY,

  BEGIN OF ty_mem,
    indent_no   TYPE zpscivilmember-indent_no,
    mdt_head    TYPE zpscivilmember-mdt_head,
    wellsid     TYPE zpscivilmember-wellsid,
    approver    TYPE zpscivilmember-approver,
    civil_rep   TYPE zpscivilmember-civil_rep,
    cm_rep      TYPE zpscivilmember-cm_rep,
    log_rep     TYPE zpscivilmember-log_rep,
    laq_rep     TYPE zpscivilmember-laq_rep,
    ggs_im_rep  TYPE zpscivilmember-ggs_im_rep,
    elec_rep    TYPE zpscivilmember-elec_rep,
    sst_rep     TYPE zpscivilmember-sst_rep,
    ji_required TYPE zpscivilmember-ji_required,
    cdate       TYPE zpscivilmember-cdate,
    laeda       TYPE zpscivilmember-laeda,
  END OF ty_mem,
  ty_t_mem TYPE STANDARD TABLE OF ty_mem WITH DEFAULT KEY,

  BEGIN OF ty_ci,
    indent_no       TYPE zpscivilindent-indent_no,
    zapprove        TYPE zpscivilindent-zapprove,
    approver        TYPE zpscivilindent-approver,
    approve_date    TYPE zpscivilindent-approve_date,
    cdate           TYPE zpscivilindent-cdate,
    cname           TYPE zpscivilindent-cname,
    laeda           TYPE zpscivilindent-laeda,
    civil_rep       TYPE zpscivilindent-civil_rep,
    civil_rep_date  TYPE zpscivilindent-civil_rep_date,
    cm_rep          TYPE zpscivilindent-cm_rep,
    cm_rep_date     TYPE zpscivilindent-cm_rep_date,
    log_rep         TYPE zpscivilindent-log_rep,
    log_rep_date    TYPE zpscivilindent-log_rep_date,
    laq_rep         TYPE zpscivilindent-laq_rep,
    laq_rep_date    TYPE zpscivilindent-laq_rep_date,
    ggs_im_rep      TYPE zpscivilindent-ggs_im_rep,
    ggs_im_rep_date TYPE zpscivilindent-ggs_im_rep_date,
    elec_rep        TYPE zpscivilindent-elec_rep,
    elec_rep_date   TYPE zpscivilindent-elec_rep_date,
    sst_rep         TYPE zpscivilindent-sst_rep,
    sst_rep_date    TYPE zpscivilindent-sst_rep_date,
    oper_mgr        TYPE zpscivilindent-oper_mgr,
    oper_mgr_date   TYPE zpscivilindent-oper_mgr_date,
  END OF ty_ci,
  ty_t_ci TYPE STANDARD TABLE OF ty_ci WITH DEFAULT KEY,

  BEGIN OF ty_wj,
    indent_no       TYPE zps_woj_plan-indent_no,
    zapprove        TYPE zps_woj_plan-zapprove,
    workflow_status TYPE zps_woj_plan-workflow_status,
    approver        TYPE zps_woj_plan-approver,
    approve_date    TYPE zps_woj_plan-approve_date,
    job_plan_date   TYPE zps_woj_plan-job_plan_date,
    job_no          TYPE zps_woj_plan-job_no,
    deploy_no       TYPE zps_woj_plan-deploy_no,
    delay_days      TYPE zps_woj_plan-delay_days,
    well_compldate  TYPE zps_woj_plan-well_compldate,
    cdate           TYPE zps_woj_plan-cdate,
    cname           TYPE zps_woj_plan-cname,
    laeda           TYPE zps_woj_plan-laeda,
    job_detail_summ TYPE zps_woj_plan-job_detail_summ,
  END OF ty_wj,
  ty_t_wj TYPE STANDARD TABLE OF ty_wj WITH DEFAULT KEY,

  BEGIN OF ty_cnt,
    indent_no TYPE zps_woj_plan-indent_no,
    cnt       TYPE i,
  END OF ty_cnt,
  ty_t_cnt TYPE STANDARD TABLE OF ty_cnt WITH DEFAULT KEY,

  BEGIN OF ty_pernr,
    pernr TYPE pa0001-pernr,
  END OF ty_pernr,

  BEGIN OF ty_name,
    pernr TYPE pa0001-pernr,
    ename TYPE pa0001-ename,
  END OF ty_name,
  ty_t_name TYPE STANDARD TABLE OF ty_name WITH DEFAULT KEY,

  BEGIN OF ty_mail,
    pernr       TYPE zpsindentmail-pernr,
    bukrs       TYPE zpsindentmail-bukrs,
    plant       TYPE zpsindentmail-plant,
    agent_role  TYPE zpsindentmail-agent_role,
    designation TYPE zpsindentmail-designation,
    ename       TYPE zpsindentmail-ename,
  END OF ty_mail,
  ty_t_mail TYPE STANDARD TABLE OF ty_mail WITH DEFAULT KEY,

  BEGIN OF ty_map,
    step TYPE char2,
    key1 TYPE char20,
    key2 TYPE char20,
  END OF ty_map,
  ty_t_map TYPE STANDARD TABLE OF ty_map WITH DEFAULT KEY,

  BEGIN OF ty_out,
    icon          TYPE icon_d,
    bukrs         TYPE zps_well_indent-bukrs,
    asset         TYPE zps_well_indent-asset,
    indent_no     TYPE zps_well_indent-indent_no,
    geo_wellno    TYPE zps_well_indent-geo_wellno,
    stage_text    TYPE char30,
    pending_with  TYPE char60,
    since_date    TYPE d,
    stuck_days    TYPE i,
    fully_appr    TYPE char3,
    appr_path     TYPE char45,
    cdate         TYPE zps_well_indent-cdate,
    wi_status     TYPE char12,
    ci_status     TYPE char20,
    mdt_done      TYPE i,
    wj_status     TYPE char12,
    wj_wf_status  TYPE zps_woj_plan-workflow_status,
    wj_cnt        TYPE i,
    job_no        TYPE zps_woj_plan-job_no,
    job_plan_date TYPE zps_woj_plan-job_plan_date,
    delay_days    TYPE zps_woj_plan-delay_days,
    stage         TYPE char12,
    stage_no      TYPE i,
    is_stuck      TYPE abap_bool,
    t_color       TYPE lvc_t_scol,
  END OF ty_out,
  ty_t_out TYPE STANDARD TABLE OF ty_out WITH DEFAULT KEY,

  BEGIN OF ty_sum,
    bukrs TYPE zps_well_indent-bukrs,
    wi    TYPE i,
    mdt   TYPE i,
    ci    TYPE i,
    woj   TYPE i,
    appr  TYPE i,
    done  TYPE i,
    stuck TYPE i,
    total TYPE i,
  END OF ty_sum,
  ty_t_sum TYPE STANDARD TABLE OF ty_sum WITH DEFAULT KEY,

  BEGIN OF ty_detail,
    step        TYPE char40,
    status      TYPE char12,
    responsible TYPE char60,
    action_owner TYPE char120,
    event_date  TYPE d,
    remark      TYPE char40,
  END OF ty_detail,
  ty_t_detail TYPE STANDARD TABLE OF ty_detail WITH DEFAULT KEY.

*----------------------------------------------------------------------*
* Selection screen
*----------------------------------------------------------------------*
DATA: gv_t_b1 TYPE c LENGTH 40,
      gv_t_b2 TYPE c LENGTH 40.

SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE gv_t_b1.
SELECT-OPTIONS: s_bukrs FOR zps_well_indent-bukrs,
                s_asset FOR zps_well_indent-asset,
                s_indno FOR zps_well_indent-indent_no,
                s_well  FOR zps_well_indent-geo_wellno,
                s_cdate FOR zps_well_indent-cdate.
SELECTION-SCREEN END OF BLOCK b1.

SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE gv_t_b2.
PARAMETERS: p_stage TYPE char12 AS LISTBOX VISIBLE LENGTH 28 DEFAULT 'ALL',
            p_stuck TYPE i DEFAULT 7,
            p_only  AS CHECKBOX.
SELECTION-SCREEN END OF BLOCK b2.

*----------------------------------------------------------------------*
* Local class: whole dashboard logic
*----------------------------------------------------------------------*
CLASS lcl_dashboard DEFINITION FINAL.

  PUBLIC SECTION.
    "! Only users with display authorization for at least one of the three
    "! processes may see the dashboard.
    METHODS check_authority.
    "! Reads the four tables and the names of the persons (no SELECT in loops).
    METHODS fetch_data.
    "! Merges the tables, finds the current step, the person it waits for
    "! and the waiting time.
    METHODS build_output.
    "! Shows the ALV.
    METHODS display.

  PRIVATE SECTION.
    DATA: mt_wi         TYPE ty_t_wi,
          mt_mem        TYPE ty_t_mem,
          mt_ci         TYPE ty_t_ci,
          mt_wj         TYPE ty_t_wj,
          mt_cnt        TYPE ty_t_cnt,
          mt_names      TYPE ty_t_name,
          mt_pernr      TYPE SORTED TABLE OF ty_pernr WITH UNIQUE KEY pernr,
          mt_out        TYPE ty_t_out,
          mt_detail     TYPE ty_t_detail,
          mv_cur_step   TYPE char2,
          mt_mail       TYPE ty_t_mail,
          mt_map        TYPE ty_t_map,
          mo_alv        TYPE REF TO cl_salv_table,
          mv_user_bukrs TYPE bukrs.

    METHODS get_user_bukrs.
    METHODS add_id
      IMPORTING iv_id TYPE clike.
    METHODS get_name
      IMPORTING iv_id          TYPE clike
      RETURNING VALUE(rv_text) TYPE char60.
    METHODS get_mdt_done
      IMPORTING is_ci          TYPE ty_ci
      RETURNING VALUE(rv_done) TYPE i.
    METHODS pending_roles
      IMPORTING is_ci          TYPE ty_ci
      RETURNING VALUE(rv_text) TYPE char60.
    METHODS last_signoff
      IMPORTING is_ci          TYPE ty_ci
      RETURNING VALUE(rv_date) TYPE d.
    METHODS role_status
      IMPORTING iv_ci_found      TYPE abap_bool
                iv_date          TYPE d
      RETURNING VALUE(rv_status) TYPE char12.
    METHODS add_detail
      IMPORTING iv_id          TYPE clike
                iv_step        TYPE clike
                iv_status      TYPE clike
                iv_responsible TYPE clike OPTIONAL
                iv_date        TYPE d OPTIONAL
                iv_owner       TYPE clike OPTIONAL.
    METHODS init_mapping.
    "! Persons of ZPSINDENTMAIL who have to act on a step (approver, MDT head ...)
    METHODS get_owner
      IMPORTING iv_step        TYPE clike
                iv_bukrs       TYPE zps_well_indent-bukrs
      RETURNING VALUE(rv_text) TYPE char120.
    METHODS build_kpi_header.
    METHODS set_columns.
    METHODS set_col
      IMPORTING iv_name TYPE lvc_fname
                iv_text TYPE scrtext_l.
    METHODS show_detail
      IMPORTING iv_row TYPE i.
    METHODS show_summary.
    METHODS on_double_click
      FOR EVENT double_click OF cl_salv_events_table
      IMPORTING row column.
    METHODS on_added_function
      FOR EVENT added_function OF cl_salv_events_table
      IMPORTING e_salv_function.

ENDCLASS.

CLASS lcl_dashboard IMPLEMENTATION.

  METHOD check_authority.
    DATA: lt_tcodes TYPE STANDARD TABLE OF tcode WITH DEFAULT KEY,
          lv_ok     TYPE abap_bool.

*   Same bypass users as the Well Indent module pool
    IF sy-uname(3) = 'CPS' OR sy-uname = 'SAP_AYAN'.
      RETURN.
    ENDIF.

    lt_tcodes = VALUE #( ( 'ZPSINDENT03' ) ( 'ZPSCIVILINDENT03' ) ( 'ZPSWOJPLAN03' ) ).

    LOOP AT lt_tcodes ASSIGNING FIELD-SYMBOL(<lv_tcode>).
      CALL FUNCTION 'AUTHORITY_CHECK_TCODE'
        EXPORTING
          tcode  = <lv_tcode>
        EXCEPTIONS
          ok     = 1
          not_ok = 2
          OTHERS = 3.
      IF sy-subrc = 1.
        lv_ok = abap_true.
        EXIT.
      ENDIF.
    ENDLOOP.

    IF lv_ok = abap_false.
      MESSAGE 'You are not authorized to view the indent dashboard' TYPE 'E'.
    ENDIF.
  ENDMETHOD.

  METHOD get_user_bukrs.
    DATA lv_pernr TYPE pa0001-pernr.

    IF |{ sy-uname }| CO '0123456789 '.
      lv_pernr = sy-uname.
      SELECT SINGLE bukrs
        FROM pa0001
        WHERE pernr = @lv_pernr
          AND begda <= @sy-datum
          AND endda >= @sy-datum
        INTO @mv_user_bukrs.
    ENDIF.

    IF mv_user_bukrs IS INITIAL.
      MESSAGE 'Company code of the user could not be determined' TYPE 'E'.
    ENDIF.
  ENDMETHOD.

  METHOD add_id.
*   Collects numeric person ids (personnel numbers) for the name lookup
    DATA(lv_id) = condense( CONV string( iv_id ) ).
    IF lv_id IS INITIAL OR lv_id NA '123456789' OR lv_id CN '0123456789'.
      RETURN.
    ENDIF.
    INSERT VALUE ty_pernr( pernr = CONV #( lv_id ) ) INTO TABLE mt_pernr.
  ENDMETHOD.

  METHOD get_name.
*   Returns "id name" for personnel numbers, the plain id otherwise
    DATA(lv_id) = condense( CONV string( iv_id ) ).
*   Empty or all zeros (e.g. CPF 00000000) = nobody assigned
    IF lv_id IS INITIAL OR lv_id CO '0'.
      RETURN.
    ENDIF.
    rv_text = lv_id.

    IF lv_id CO '0123456789'.
      READ TABLE mt_names ASSIGNING FIELD-SYMBOL(<ls_name>)
           WITH KEY pernr = CONV pa0001-pernr( lv_id ) BINARY SEARCH.
      IF sy-subrc = 0.
        rv_text = |{ lv_id ALPHA = OUT } { <ls_name>-ename }|.
      ELSE.
        rv_text = |{ lv_id ALPHA = OUT }|.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD fetch_data.
    DATA: lr_bukrs TYPE RANGE OF bukrs,
          ls_cnt   TYPE ty_cnt.

    IF gc_own_bukrs_only = abap_true
    AND sy-uname(3) <> 'CPS' AND sy-uname <> 'SAP_AYAN'.
      get_user_bukrs( ).
      lr_bukrs = VALUE #( ( sign = 'I' option = 'EQ' low = mv_user_bukrs ) ).
    ENDIF.

*   1. Well indent = driving table (deleted indents are never shown)
    SELECT indent_no, geo_wellno, bukrs, asset, zapprove, approver,
           approve_date, cdate, cname, laeda
      FROM zps_well_indent
      WHERE indent_no  IN @s_indno
        AND geo_wellno IN @s_well
        AND bukrs      IN @s_bukrs
        AND bukrs      IN @lr_bukrs
        AND asset      IN @s_asset
        AND cdate      IN @s_cdate
        AND deletion   <> 'X'
      INTO CORRESPONDING FIELDS OF TABLE @mt_wi.

    IF mt_wi IS INITIAL.
      RETURN.
    ENDIF.
    SORT mt_wi BY indent_no.

*   2. MDT head / members
    SELECT indent_no, mdt_head, wellsid, approver,
           civil_rep, cm_rep, log_rep, laq_rep, ggs_im_rep, elec_rep, sst_rep,
           ji_required, cdate, laeda
      FROM zpscivilmember
      FOR ALL ENTRIES IN @mt_wi
      WHERE indent_no = @mt_wi-indent_no
        AND deletion  <> 'X'
      INTO CORRESPONDING FIELDS OF TABLE @mt_mem.
    SORT mt_mem BY indent_no.

*   3. Civil indent
    SELECT indent_no, zapprove, approver, approve_date, cdate, cname, laeda,
           civil_rep, civil_rep_date, cm_rep, cm_rep_date,
           log_rep, log_rep_date, laq_rep, laq_rep_date,
           ggs_im_rep, ggs_im_rep_date, elec_rep, elec_rep_date,
           sst_rep, sst_rep_date, oper_mgr, oper_mgr_date
      FROM zpscivilindent
      FOR ALL ENTRIES IN @mt_wi
      WHERE indent_no = @mt_wi-indent_no
        AND deletion  <> 'X'
      INTO CORRESPONDING FIELDS OF TABLE @mt_ci.
    SORT mt_ci BY indent_no.

*   4. WOJ plan
    SELECT indent_no, zapprove, workflow_status, approver, approve_date,
           job_plan_date, job_no, deploy_no, delay_days, well_compldate,
           cdate, cname, laeda, job_detail_summ
      FROM zps_woj_plan
      FOR ALL ENTRIES IN @mt_wi
      WHERE indent_no = @mt_wi-indent_no
        AND deletion  <> 'X'
      INTO CORRESPONDING FIELDS OF TABLE @mt_wj.

*   An indent may have more than one WOJ plan: count them, keep the latest
    SORT mt_wj BY indent_no ASCENDING job_plan_date DESCENDING.
    LOOP AT mt_wj ASSIGNING FIELD-SYMBOL(<ls_wj>).
      CLEAR ls_cnt.
      ls_cnt-indent_no = <ls_wj>-indent_no.
      ls_cnt-cnt       = 1.
      COLLECT ls_cnt INTO mt_cnt.
    ENDLOOP.
    SORT mt_cnt BY indent_no.
    DELETE ADJACENT DUPLICATES FROM mt_wj COMPARING indent_no.

*   5. Names of all persons that appear (one SELECT)
    LOOP AT mt_wi ASSIGNING FIELD-SYMBOL(<ls_wi>).
      add_id( <ls_wi>-approver ).
      add_id( <ls_wi>-cname ).
    ENDLOOP.
    LOOP AT mt_mem ASSIGNING FIELD-SYMBOL(<ls_mem>).
      add_id( <ls_mem>-mdt_head ).
      add_id( <ls_mem>-wellsid ).
      add_id( <ls_mem>-approver ).
      add_id( <ls_mem>-civil_rep ).  add_id( <ls_mem>-cm_rep ).
      add_id( <ls_mem>-log_rep ).    add_id( <ls_mem>-laq_rep ).
      add_id( <ls_mem>-ggs_im_rep ). add_id( <ls_mem>-elec_rep ).
      add_id( <ls_mem>-sst_rep ).
    ENDLOOP.
    LOOP AT mt_ci ASSIGNING FIELD-SYMBOL(<ls_ci>).
      add_id( <ls_ci>-approver ).    add_id( <ls_ci>-cname ).
      add_id( <ls_ci>-civil_rep ).   add_id( <ls_ci>-cm_rep ).
      add_id( <ls_ci>-log_rep ).     add_id( <ls_ci>-laq_rep ).
      add_id( <ls_ci>-ggs_im_rep ).  add_id( <ls_ci>-elec_rep ).
      add_id( <ls_ci>-sst_rep ).     add_id( <ls_ci>-oper_mgr ).
    ENDLOOP.
    LOOP AT mt_wj ASSIGNING <ls_wj>.
      add_id( <ls_wj>-approver ).
      add_id( <ls_wj>-cname ).
    ENDLOOP.

    IF mt_pernr IS NOT INITIAL.
      SELECT pernr, ename
        FROM pa0001
        FOR ALL ENTRIES IN @mt_pernr
        WHERE pernr = @mt_pernr-pernr
          AND begda <= @sy-datum
          AND endda >= @sy-datum
        INTO CORRESPONDING FIELDS OF TABLE @mt_names.
      SORT mt_names BY pernr.
      DELETE ADJACENT DUPLICATES FROM mt_names COMPARING pernr.
    ENDIF.

*   6. Persons maintained in ZPSINDENTMAIL (approvers, MDT head ...), small table
    SELECT pernr, bukrs, plant, agent_role, designation, ename
      FROM zpsindentmail
      INTO CORRESPONDING FIELDS OF TABLE @mt_mail.
    SORT mt_mail BY agent_role pernr.
    init_mapping( ).
  ENDMETHOD.

  METHOD init_mapping.
*   WHICH ZPSINDENTMAIL ROLE ACTS ON WHICH STEP OF THE JOURNEY.
*   The text of AGENT_ROLE is searched (upper case, "contains") for KEY1 and
*   KEY2. Both must be part of the role text, KEY2 may be empty.
*   >>> ADJUST THIS TABLE to the AGENT_ROLE texts used in your system. <<<
    mt_map = VALUE #(
      ( step = '2' key1 = 'WELL'  key2 = 'APPR'  )   " well indent approval
      ( step = '3' key1 = 'MDT'   key2 = 'DEFIN' )   " who defines the MDT head
      ( step = '3' key1 = 'MDT'   key2 = 'HEAD'  )   " MDT head
      ( step = '4' key1 = 'MDT'   key2 = 'HEAD'  )   " MDT head fills the members
      ( step = '6' key1 = 'CIVIL' key2 = 'APPR'  )   " civil indent approval
      ( step = '8' key1 = 'WOJ'   key2 = 'APPR'  ) ). " WOJ plan approval
  ENDMETHOD.

  METHOD get_owner.
    DATA: lv_role   TYPE string,
          lv_text   TYPE string,
          lv_pass   TYPE i,
          lv_mapped TYPE abap_bool,
          lt_seen   TYPE SORTED TABLE OF syuname WITH UNIQUE KEY table_line.

*   Pass 1: both keywords in the role text.
*   Pass 2 (only when pass 1 found nobody): second keyword only, marked "(check role)".
    DO 2 TIMES.
      lv_pass = sy-index.

      LOOP AT mt_map ASSIGNING FIELD-SYMBOL(<ls_map>) WHERE step = iv_step.
        lv_mapped = abap_true.

        LOOP AT mt_mail ASSIGNING FIELD-SYMBOL(<ls_mail>).
*         Person of another company code is not relevant (blank = all)
          IF <ls_mail>-bukrs IS NOT INITIAL AND <ls_mail>-bukrs <> iv_bukrs.
            CONTINUE.
          ENDIF.

          lv_role = to_upper( CONV string( <ls_mail>-agent_role ) ).
          IF lv_pass = 1.
            IF NOT ( lv_role CS <ls_map>-key1
                 AND ( <ls_map>-key2 IS INITIAL OR lv_role CS <ls_map>-key2 ) ).
              CONTINUE.
            ENDIF.
          ELSE.
            IF <ls_map>-key2 IS INITIAL OR NOT lv_role CS <ls_map>-key2.
              CONTINUE.
            ENDIF.
          ENDIF.

          INSERT <ls_mail>-pernr INTO TABLE lt_seen.
          IF sy-subrc <> 0.
            CONTINUE.                       " same person already listed
          ENDIF.

          lv_text = lv_text && COND string( WHEN lv_text IS NOT INITIAL THEN `; ` )
                  && |{ <ls_mail>-agent_role }: { <ls_mail>-pernr ALPHA = OUT } { <ls_mail>-ename }|.
        ENDLOOP.
      ENDLOOP.

      IF lv_text IS NOT INITIAL OR lv_mapped = abap_false.
        EXIT.
      ENDIF.
    ENDDO.

    IF lv_mapped = abap_false.
      RETURN.                               " this step has no action owner
    ENDIF.

    IF lv_text IS INITIAL.
      rv_text = 'Not maintained in ZPSINDENTMAIL'.
    ELSEIF lv_pass = 2.
      rv_text = |(check role) { lv_text }|.
    ELSE.
      rv_text = lv_text.
    ENDIF.
  ENDMETHOD.

  METHOD get_mdt_done.
    rv_done = COND i( WHEN is_ci-civil_rep_date  IS NOT INITIAL THEN 1 ELSE 0 )
            + COND i( WHEN is_ci-cm_rep_date     IS NOT INITIAL THEN 1 ELSE 0 )
            + COND i( WHEN is_ci-log_rep_date    IS NOT INITIAL THEN 1 ELSE 0 )
            + COND i( WHEN is_ci-laq_rep_date    IS NOT INITIAL THEN 1 ELSE 0 )
            + COND i( WHEN is_ci-ggs_im_rep_date IS NOT INITIAL THEN 1 ELSE 0 )
            + COND i( WHEN is_ci-elec_rep_date   IS NOT INITIAL THEN 1 ELSE 0 )
            + COND i( WHEN is_ci-sst_rep_date    IS NOT INITIAL THEN 1 ELSE 0 ).
  ENDMETHOD.

  METHOD pending_roles.
*   Roles that have not done the final submit yet, e.g. "Civil, LAQ, SST"
    DATA lt_roles TYPE string_table.

    IF is_ci-civil_rep_date  IS INITIAL. APPEND 'Civil' TO lt_roles. ENDIF.
    IF is_ci-cm_rep_date     IS INITIAL. APPEND 'C&M'   TO lt_roles. ENDIF.
    IF is_ci-log_rep_date    IS INITIAL. APPEND 'Logistics' TO lt_roles. ENDIF.
    IF is_ci-laq_rep_date    IS INITIAL. APPEND 'LAQ'   TO lt_roles. ENDIF.
    IF is_ci-ggs_im_rep_date IS INITIAL. APPEND 'GGS IM' TO lt_roles. ENDIF.
    IF is_ci-elec_rep_date   IS INITIAL. APPEND 'Electrical' TO lt_roles. ENDIF.
    IF is_ci-sst_rep_date    IS INITIAL. APPEND 'SST'   TO lt_roles. ENDIF.

    rv_text = concat_lines_of( table = lt_roles sep = `, ` ).
  ENDMETHOD.

  METHOD last_signoff.
*   Date of the last MDT final submit
    DATA lt_dates TYPE STANDARD TABLE OF d WITH DEFAULT KEY.

    lt_dates = VALUE #( ( is_ci-civil_rep_date ) ( is_ci-cm_rep_date )
                        ( is_ci-log_rep_date )   ( is_ci-laq_rep_date )
                        ( is_ci-ggs_im_rep_date ) ( is_ci-elec_rep_date )
                        ( is_ci-sst_rep_date ) ).
    SORT lt_dates DESCENDING.
    READ TABLE lt_dates INTO rv_date INDEX 1.
  ENDMETHOD.

  METHOD build_output.
    FIELD-SYMBOLS: <ls_ci>  TYPE ty_ci,
                   <ls_wj>  TYPE ty_wj,
                   <ls_mem> TYPE ty_mem.
    DATA: ls_out      TYPE ty_out,
          ls_cnt      TYPE ty_cnt,
          lv_mdt      TYPE i,
          lv_woj_done TYPE abap_bool,
          lv_ci_ok    TYPE abap_bool,
          lv_no       TYPE i,
          lv_color    TYPE i,
          lv_since    TYPE d,
          lv_with     TYPE char60,
          lv_ci_char  TYPE c LENGTH 1,
          lv_wj_char  TYPE c LENGTH 1,
          lv_wi_char  TYPE c LENGTH 1,
          lv_mdt_txt  TYPE string,
          lv_members_empty TYPE abap_bool.

    LOOP AT mt_wi ASSIGNING FIELD-SYMBOL(<ls_wi>).
      CLEAR: ls_out, ls_cnt, lv_mdt, lv_woj_done, lv_ci_ok, lv_no, lv_since, lv_with,
             lv_members_empty.
      UNASSIGN: <ls_ci>, <ls_wj>, <ls_mem>.

      READ TABLE mt_mem ASSIGNING <ls_mem>
           WITH KEY indent_no = <ls_wi>-indent_no BINARY SEARCH.
      READ TABLE mt_ci ASSIGNING <ls_ci>
           WITH KEY indent_no = <ls_wi>-indent_no BINARY SEARCH.
      READ TABLE mt_wj ASSIGNING <ls_wj>
           WITH KEY indent_no = <ls_wi>-indent_no BINARY SEARCH.

      ls_out-bukrs      = <ls_wi>-bukrs.
      ls_out-asset      = <ls_wi>-asset.
      ls_out-indent_no  = <ls_wi>-indent_no.
      ls_out-geo_wellno = <ls_wi>-geo_wellno.
      ls_out-cdate      = <ls_wi>-cdate.

*     ---- status texts
      ls_out-wi_status = SWITCH char12( <ls_wi>-zapprove
                           WHEN 'D' THEN 'Draft'
                           WHEN 'S' THEN 'Submitted'
                           WHEN 'A' THEN 'Approved'
                           WHEN 'R' THEN 'Rejected'
                           ELSE 'Draft' ).

      IF <ls_ci> IS ASSIGNED.
        lv_mdt = get_mdt_done( <ls_ci> ).
        ls_out-mdt_done = lv_mdt.
        CASE <ls_ci>-zapprove.
          WHEN 'A'.
            ls_out-ci_status = 'Approved'.
          WHEN 'S'.
            ls_out-ci_status = |Submitted { lv_mdt }/{ gc_mdt_roles }|.
          WHEN OTHERS.
            ls_out-ci_status = 'Draft'.
        ENDCASE.
*       Civil indent is complete when approved, or - if no approver is
*       defined - when all MDT roles did the final submit
        IF <ls_ci>-zapprove = 'A'.
          lv_ci_ok = abap_true.
        ELSEIF <ls_ci>-zapprove = 'S' AND lv_mdt >= gc_mdt_roles
           AND <ls_ci>-approver IS INITIAL.
          lv_ci_ok = abap_true.
        ENDIF.
      ELSE.
        ls_out-ci_status = 'Not created'.
      ENDIF.

      IF <ls_wj> IS ASSIGNED.
        lv_woj_done = xsdbool( <ls_wj>-job_detail_summ IS NOT INITIAL ).
        ls_out-job_no        = <ls_wj>-job_no.
        ls_out-job_plan_date = <ls_wj>-job_plan_date.
        ls_out-delay_days    = <ls_wj>-delay_days.
        ls_out-wj_wf_status  = <ls_wj>-workflow_status.
        ls_out-wj_status = COND char12( WHEN lv_woj_done = abap_true THEN 'Completed'
                                        WHEN <ls_wj>-zapprove = 'A'  THEN 'Approved'
                                        WHEN <ls_wj>-zapprove = 'S'  THEN 'Submitted'
                                        WHEN <ls_wj>-zapprove = 'R'  THEN 'Rejected'
                                        ELSE 'Draft' ).
        READ TABLE mt_cnt INTO ls_cnt
             WITH KEY indent_no = <ls_wi>-indent_no BINARY SEARCH.
        ls_out-wj_cnt = ls_cnt-cnt.
      ELSE.
        ls_out-wj_status = 'Not started'.
      ENDIF.

*     ---- current step (1..15) = where the indent is stuck
      IF <ls_wj> IS ASSIGNED AND lv_woj_done = abap_true.
        lv_no = 15.
      ELSEIF <ls_wj> IS ASSIGNED.
        CASE <ls_wj>-zapprove.
          WHEN 'A'.     lv_no = 14.
          WHEN 'S'.     lv_no = 12.
          WHEN 'R'.     lv_no = 13.
          WHEN OTHERS.  lv_no = 11.
        ENDCASE.
      ELSEIF <ls_wi>-zapprove = 'R'.
        lv_no = 2.
      ELSEIF <ls_wi>-zapprove = 'S'.
        lv_no = 3.
      ELSEIF <ls_wi>-zapprove <> 'A'.
        lv_no = 1.
      ELSEIF <ls_ci> IS NOT ASSIGNED.
        IF <ls_mem> IS NOT ASSIGNED.
          lv_no = 4.
        ELSE.
          lv_members_empty = xsdbool( <ls_mem>-ji_required = 'X'
                                  AND <ls_mem>-civil_rep  IS INITIAL
                                  AND <ls_mem>-cm_rep     IS INITIAL
                                  AND <ls_mem>-log_rep    IS INITIAL
                                  AND <ls_mem>-laq_rep    IS INITIAL
                                  AND <ls_mem>-ggs_im_rep IS INITIAL
                                  AND <ls_mem>-elec_rep   IS INITIAL
                                  AND <ls_mem>-sst_rep    IS INITIAL ).
          IF lv_members_empty = abap_true.
            lv_no = 5.
          ELSE.
            lv_no = 6.
          ENDIF.
        ENDIF.
      ELSEIF <ls_ci>-zapprove <> 'S' AND <ls_ci>-zapprove <> 'A'.
        lv_no = 7.
      ELSEIF lv_ci_ok = abap_false.
        IF lv_mdt < gc_mdt_roles.
          lv_no = 8.
        ELSE.
          lv_no = 9.
        ENDIF.
      ELSE.
        lv_no = 10.
      ENDIF.
      ls_out-stage_no = lv_no.

*     ---- text, phase, person it waits for, since when
      CASE lv_no.
        WHEN 1.
          ls_out-stage_text = 'Well indent in draft'.
          ls_out-stage = gc_ph_wi.
          lv_with  = get_name( <ls_wi>-cname ).
          lv_since = COND #( WHEN <ls_wi>-laeda IS NOT INITIAL THEN <ls_wi>-laeda ELSE <ls_wi>-cdate ).
        WHEN 2.
          ls_out-stage_text = 'Well indent rejected'.
          ls_out-stage = gc_ph_wi.
          lv_with  = get_name( <ls_wi>-cname ).
          lv_since = COND #( WHEN <ls_wi>-approve_date IS NOT INITIAL THEN <ls_wi>-approve_date ELSE <ls_wi>-laeda ).
        WHEN 3.
          ls_out-stage_text = 'Waiting well indent approval'.
          ls_out-stage = gc_ph_wi.
          lv_with  = get_name( <ls_wi>-approver ).
          lv_since = COND #( WHEN <ls_wi>-laeda IS NOT INITIAL THEN <ls_wi>-laeda ELSE <ls_wi>-cdate ).
        WHEN 4.
          ls_out-stage_text = 'Waiting for MDT head'.
          ls_out-stage = gc_ph_mdt.
          lv_with  = 'MDT definer'.
          lv_since = COND #( WHEN <ls_wi>-approve_date IS NOT INITIAL THEN <ls_wi>-approve_date ELSE <ls_wi>-laeda ).
        WHEN 5.
          ls_out-stage_text = 'Waiting for MDT members'.
          ls_out-stage = gc_ph_mdt.
          lv_with  = get_name( <ls_mem>-mdt_head ).
          lv_since = <ls_mem>-cdate.
        WHEN 6.
          ls_out-stage_text = 'Civil indent not created'.
          ls_out-stage = gc_ph_mdt.
          lv_with  = COND #( WHEN <ls_mem>-mdt_head IS NOT INITIAL THEN get_name( <ls_mem>-mdt_head ) ELSE 'MDT team' ).
          lv_since = COND #( WHEN <ls_mem>-laeda IS NOT INITIAL THEN <ls_mem>-laeda ELSE <ls_mem>-cdate ).
        WHEN 7.
          ls_out-stage_text = 'Civil indent in draft'.
          ls_out-stage = gc_ph_ci.
          lv_with  = get_name( <ls_ci>-cname ).
          lv_since = <ls_ci>-cdate.
        WHEN 8.
          ls_out-stage_text = |MDT sign-off { lv_mdt }/{ gc_mdt_roles }|.
          ls_out-stage = gc_ph_ci.
          lv_with  = pending_roles( <ls_ci> ).
          lv_since = COND #( WHEN <ls_ci>-laeda IS NOT INITIAL THEN <ls_ci>-laeda ELSE <ls_ci>-cdate ).
        WHEN 9.
          ls_out-stage_text = 'Waiting civil indent approval'.
          ls_out-stage = gc_ph_ci.
          lv_with  = get_name( <ls_ci>-approver ).
          lv_since = last_signoff( <ls_ci> ).
        WHEN 10.
          ls_out-stage_text = 'WOJ plan not started'.
          ls_out-stage = gc_ph_woj.
          lv_with  = 'WOJ plan creator'.
          lv_since = COND #( WHEN <ls_ci>-approve_date IS NOT INITIAL THEN <ls_ci>-approve_date
                             ELSE last_signoff( <ls_ci> ) ).
        WHEN 11.
          ls_out-stage_text = 'WOJ plan in draft'.
          ls_out-stage = gc_ph_woj.
          lv_with  = get_name( <ls_wj>-cname ).
          lv_since = <ls_wj>-cdate.
        WHEN 12.
          ls_out-stage_text = 'Waiting WOJ plan approval'.
          ls_out-stage = gc_ph_woj.
          lv_with  = get_name( <ls_wj>-approver ).
          lv_since = COND #( WHEN <ls_wj>-laeda IS NOT INITIAL THEN <ls_wj>-laeda ELSE <ls_wj>-cdate ).
        WHEN 13.
          ls_out-stage_text = 'WOJ plan rejected'.
          ls_out-stage = gc_ph_woj.
          lv_with  = get_name( <ls_wj>-cname ).
          lv_since = COND #( WHEN <ls_wj>-laeda IS NOT INITIAL THEN <ls_wj>-laeda ELSE <ls_wj>-cdate ).
        WHEN 14.
          ls_out-stage_text = 'Fully approved - job pending'.
          ls_out-stage = gc_ph_appr.
          lv_with  = 'Job execution'.
          lv_since = COND #( WHEN <ls_wj>-approve_date IS NOT INITIAL THEN <ls_wj>-approve_date ELSE <ls_wj>-laeda ).
        WHEN 15.
          ls_out-stage_text = 'Completed'.
          ls_out-stage = gc_ph_done.
      ENDCASE.

      ls_out-pending_with = lv_with.
      ls_out-since_date   = lv_since.
      ls_out-fully_appr   = COND #( WHEN lv_no >= 14 THEN 'Yes' ELSE 'No' ).

*     ---- how long is it waiting
      IF lv_since IS NOT INITIAL AND lv_no < 15.
        ls_out-stuck_days = sy-datum - lv_since.
        IF ls_out-stuck_days > p_stuck AND lv_no < 14.
          ls_out-is_stuck = abap_true.
        ENDIF.
      ENDIF.

*     ---- approval path at a glance: WI A | MDT 7/7 | CI S | WOJ -
      lv_wi_char = COND #( WHEN <ls_wi>-zapprove IS INITIAL THEN 'D' ELSE <ls_wi>-zapprove ).
      IF <ls_ci> IS ASSIGNED.
        lv_ci_char = COND #( WHEN <ls_ci>-zapprove IS INITIAL THEN 'D' ELSE <ls_ci>-zapprove ).
        lv_mdt_txt = |{ lv_mdt }/{ gc_mdt_roles }|.
      ELSE.
        lv_ci_char = '-'.
        lv_mdt_txt = '-'.
      ENDIF.
      IF <ls_wj> IS ASSIGNED.
        lv_wj_char = COND #( WHEN lv_woj_done = abap_true THEN 'C'
                             WHEN <ls_wj>-zapprove IS INITIAL THEN 'D'
                             ELSE <ls_wj>-zapprove ).
      ELSE.
        lv_wj_char = '-'.
      ENDIF.
      ls_out-appr_path = |WI { lv_wi_char } / MDT { lv_mdt_txt } / CI { lv_ci_char } / WOJ { lv_wj_char }|.

*     ---- icon and colours
      IF lv_no >= 14.
        ls_out-icon = gc_icon_green.
      ELSEIF lv_no = 2 OR lv_no = 13 OR ls_out-is_stuck = abap_true.
        ls_out-icon = gc_icon_red.
      ELSE.
        ls_out-icon = gc_icon_yellow.
      ENDIF.

      lv_color = SWITCH i( ls_out-stage
                   WHEN gc_ph_wi   THEN 3
                   WHEN gc_ph_mdt  THEN 7
                   WHEN gc_ph_ci   THEN 4
                   WHEN gc_ph_woj  THEN 1
                   ELSE 5 ).
      IF lv_no = 2 OR lv_no = 13.
        lv_color = 6.
      ENDIF.
      APPEND VALUE #( fname = 'STAGE_TEXT' color-col = lv_color color-int = 0 color-inv = 0 )
             TO ls_out-t_color.
      IF ls_out-is_stuck = abap_true.
        APPEND VALUE #( fname = 'STUCK_DAYS' color-col = 6 color-int = 1 color-inv = 0 )
               TO ls_out-t_color.
      ENDIF.

*     ---- display filters
      IF p_stage <> gc_ph_all AND ls_out-stage <> p_stage.
        CONTINUE.
      ENDIF.
      IF p_only = abap_true AND ls_out-is_stuck = abap_false.
        CONTINUE.
      ENDIF.

      APPEND ls_out TO mt_out.
    ENDLOOP.

*   Process order first, longest waiting first inside a step
    SORT mt_out BY stage_no ASCENDING stuck_days DESCENDING.
  ENDMETHOD.

  METHOD display.
    IF mt_out IS INITIAL.
      MESSAGE 'No indents found for the selection' TYPE 'S' DISPLAY LIKE 'I'.
      RETURN.
    ENDIF.

    TRY.
        cl_salv_table=>factory(
          IMPORTING r_salv_table = mo_alv
          CHANGING  t_table      = mt_out ).
      CATCH cx_salv_msg INTO DATA(lx_msg).
        MESSAGE lx_msg->get_text( ) TYPE 'S' DISPLAY LIKE 'E'.
        RETURN.
    ENDTRY.

*   Toolbar: standard functions + summary button
    mo_alv->get_functions( )->set_all( abap_true ).
    TRY.
        mo_alv->get_functions( )->add_function(
          name     = 'ZSUMMARY'
          text     = 'Summary by CC'
          tooltip  = 'Count per company code and step'
          position = if_salv_c_function_position=>right_of_salv_functions ).
      CATCH cx_salv_existing cx_salv_wrong_call.
        " button not available - the report still works
    ENDTRY.

    set_columns( ).
    build_kpi_header( ).

    DATA(lo_settings) = mo_alv->get_display_settings( ).
    lo_settings->set_list_header( 'Indent pipeline dashboard - where is my indent stuck' ).
    lo_settings->set_striped_pattern( abap_true ).

    DATA(lo_layout) = mo_alv->get_layout( ).
    lo_layout->set_key( VALUE #( report = sy-repid ) ).
    lo_layout->set_save_restriction( if_salv_c_layout=>restrict_none ).
    lo_layout->set_default( abap_true ).

    mo_alv->get_selections( )->set_selection_mode( if_salv_c_selection_mode=>row_column ).

    DATA(lo_events) = mo_alv->get_event( ).
    SET HANDLER on_double_click   FOR lo_events.
    SET HANDLER on_added_function FOR lo_events.

    mo_alv->display( ).
  ENDMETHOD.

  METHOD build_kpi_header.
    DATA: lt_cnt TYPE int4_table.

    lt_cnt = VALUE #( ( 0 ) ( 0 ) ( 0 ) ( 0 ) ( 0 ) ( 0 ) ( 0 ) ( 0 ) ( 0 ) ).

    LOOP AT mt_out ASSIGNING FIELD-SYMBOL(<ls_out>).
      lt_cnt[ 1 ] = lt_cnt[ 1 ] + 1.
      CASE <ls_out>-stage.
        WHEN gc_ph_wi.   lt_cnt[ 2 ] = lt_cnt[ 2 ] + 1.
        WHEN gc_ph_mdt.  lt_cnt[ 3 ] = lt_cnt[ 3 ] + 1.
        WHEN gc_ph_ci.   lt_cnt[ 4 ] = lt_cnt[ 4 ] + 1.
        WHEN gc_ph_woj.  lt_cnt[ 5 ] = lt_cnt[ 5 ] + 1.
        WHEN gc_ph_appr. lt_cnt[ 6 ] = lt_cnt[ 6 ] + 1.
        WHEN gc_ph_done. lt_cnt[ 7 ] = lt_cnt[ 7 ] + 1.
      ENDCASE.
      IF <ls_out>-is_stuck = abap_true.
        lt_cnt[ 8 ] = lt_cnt[ 8 ] + 1.
      ENDIF.
      IF <ls_out>-stage_no = 2 OR <ls_out>-stage_no = 13.
        lt_cnt[ 9 ] = lt_cnt[ 9 ] + 1.
      ENDIF.
    ENDLOOP.

    DATA(lo_grid) = NEW cl_salv_form_layout_grid( ).
    lo_grid->create_header_information(
      row = 1 column = 1 text = 'Indent pipeline dashboard' tooltip = 'Indent pipeline dashboard' ).

    DATA(lt_kpi) = VALUE string_table(
      ( |Indents in pipeline| )
      ( |1 Well indent| )
      ( |2 MDT head / members| )
      ( |3 Civil indent| )
      ( |4 WOJ plan| )
      ( |Fully approved - job pending| )
      ( |Completed| )
      ( |Stuck more than { p_stuck } days| )
      ( |Rejected| ) ).

    DATA(lv_row) = 2.
    LOOP AT lt_kpi ASSIGNING FIELD-SYMBOL(<lv_kpi>).
      DATA(lv_idx) = sy-tabix.
      lo_grid->create_label( row = lv_row column = 1 text = |{ <lv_kpi> }:| tooltip = |{ <lv_kpi> }| ).
      lo_grid->create_text(  row = lv_row column = 2 text = |{ lt_cnt[ lv_idx ] }| tooltip = '' ).
      IF lt_cnt[ 1 ] > 0 AND lv_idx > 1.
        lo_grid->create_text( row = lv_row column = 3
                              text = |{ lt_cnt[ lv_idx ] * 100 / lt_cnt[ 1 ] DECIMALS = 0 } %| tooltip = '' ).
      ENDIF.
      lv_row = lv_row + 1.
    ENDLOOP.

    mo_alv->set_top_of_list( lo_grid ).
    mo_alv->set_top_of_list_print( lo_grid ).
  ENDMETHOD.

  METHOD set_columns.
    DATA(lo_cols) = mo_alv->get_columns( ).
    lo_cols->set_optimize( abap_true ).

    TRY.
        lo_cols->set_color_column( 'T_COLOR' ).
      CATCH cx_salv_data_error.
    ENDTRY.

    set_col( iv_name = 'ICON'          iv_text = 'Status' ).
    set_col( iv_name = 'BUKRS'         iv_text = 'Co.code' ).
    set_col( iv_name = 'ASSET'         iv_text = 'Asset' ).
    set_col( iv_name = 'INDENT_NO'     iv_text = 'Indent No' ).
    set_col( iv_name = 'GEO_WELLNO'    iv_text = 'Well No' ).
    set_col( iv_name = 'STAGE_TEXT'    iv_text = 'Where it is now' ).
    set_col( iv_name = 'PENDING_WITH'  iv_text = 'Pending with' ).
    set_col( iv_name = 'SINCE_DATE'    iv_text = 'Waiting since' ).
    set_col( iv_name = 'STUCK_DAYS'    iv_text = 'Days waiting' ).
    set_col( iv_name = 'FULLY_APPR'    iv_text = 'Fully approved' ).
    set_col( iv_name = 'APPR_PATH'     iv_text = 'Approval path' ).
    set_col( iv_name = 'CDATE'         iv_text = 'Indent created on' ).
    set_col( iv_name = 'WI_STATUS'     iv_text = 'Well indent' ).
    set_col( iv_name = 'CI_STATUS'     iv_text = 'Civil indent' ).
    set_col( iv_name = 'MDT_DONE'      iv_text = 'MDT done' ).
    set_col( iv_name = 'WJ_STATUS'     iv_text = 'WOJ plan' ).
    set_col( iv_name = 'WJ_WF_STATUS'  iv_text = 'WOJ workflow code' ).
    set_col( iv_name = 'WJ_CNT'        iv_text = 'WOJ plans' ).
    set_col( iv_name = 'JOB_NO'        iv_text = 'Job No' ).
    set_col( iv_name = 'JOB_PLAN_DATE' iv_text = 'Job plan date' ).
    set_col( iv_name = 'DELAY_DAYS'    iv_text = 'Delay days' ).

    TRY.
        CAST cl_salv_column_table( lo_cols->get_column( 'ICON' ) )->set_icon( if_salv_c_bool_sap=>true ).
        lo_cols->get_column( 'STAGE' )->set_technical( abap_true ).
        lo_cols->get_column( 'STAGE_NO' )->set_technical( abap_true ).
        lo_cols->get_column( 'IS_STUCK' )->set_technical( abap_true ).
        lo_cols->get_column( 'T_COLOR' )->set_technical( abap_true ).
      CATCH cx_salv_not_found.
    ENDTRY.
  ENDMETHOD.

  METHOD set_col.
    TRY.
        DATA(lo_col) = mo_alv->get_columns( )->get_column( iv_name ).
        lo_col->set_short_text( CONV #( iv_text ) ).
        lo_col->set_medium_text( CONV #( iv_text ) ).
        lo_col->set_long_text( iv_text ).
      CATCH cx_salv_not_found.
    ENDTRY.
  ENDMETHOD.

  METHOD role_status.
    IF iv_ci_found = abap_false.
      rv_status = 'Waiting'.
    ELSEIF iv_date IS NOT INITIAL.
      rv_status = 'Done'.
    ELSE.
      rv_status = 'Pending'.
    ENDIF.
  ENDMETHOD.

  METHOD add_detail.
*   The step where the indent is stuck gets a marker
    APPEND VALUE #( step        = iv_step
                    status      = iv_status
                    responsible = iv_responsible
                    action_owner = iv_owner
                    event_date  = iv_date
                    remark      = COND #( WHEN iv_id = mv_cur_step AND iv_status <> 'Done'
                                          THEN '<< stuck here' ) ) TO mt_detail.
  ENDMETHOD.

  METHOD show_detail.
    FIELD-SYMBOLS: <ls_ci>  TYPE ty_ci,
                   <ls_wj>  TYPE ty_wj,
                   <ls_mem> TYPE ty_mem.
    DATA: lv_ci_found  TYPE abap_bool,
          lv_wj_found  TYPE abap_bool,
          lv_mem_found TYPE abap_bool,
          lv_st        TYPE char12.

    READ TABLE mt_out ASSIGNING FIELD-SYMBOL(<ls_out>) INDEX iv_row.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    READ TABLE mt_wi ASSIGNING FIELD-SYMBOL(<ls_wi>)
         WITH KEY indent_no = <ls_out>-indent_no BINARY SEARCH.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    READ TABLE mt_mem ASSIGNING <ls_mem> WITH KEY indent_no = <ls_out>-indent_no BINARY SEARCH.
    lv_mem_found = xsdbool( sy-subrc = 0 ).
    READ TABLE mt_ci ASSIGNING <ls_ci> WITH KEY indent_no = <ls_out>-indent_no BINARY SEARCH.
    lv_ci_found = xsdbool( sy-subrc = 0 ).
    READ TABLE mt_wj ASSIGNING <ls_wj> WITH KEY indent_no = <ls_out>-indent_no BINARY SEARCH.
    lv_wj_found = xsdbool( sy-subrc = 0 ).

*   Which step of the journey is the current one
    mv_cur_step = SWITCH char2( <ls_out>-stage_no
                    WHEN 1 THEN '1'  WHEN 2 THEN '2'  WHEN 3 THEN '2'
                    WHEN 4 THEN '3'  WHEN 5 THEN '4'  WHEN 6 THEN '5'
                    WHEN 7 THEN '5'  WHEN 8 THEN '4'  WHEN 9 THEN '6'
                    WHEN 10 THEN '7' WHEN 11 THEN '7' WHEN 12 THEN '8'
                    WHEN 13 THEN '8' WHEN 14 THEN '9'
                    ELSE '' ).

    CLEAR mt_detail.

*   1 + 2  Well indent
    add_detail( iv_id = '1' iv_step = '1. Well indent created' iv_status = 'Done'
                iv_responsible = get_name( <ls_wi>-cname ) iv_date = <ls_wi>-cdate ).
    lv_st = SWITCH char12( <ls_wi>-zapprove
              WHEN 'A' THEN 'Done'
              WHEN 'S' THEN 'Pending'
              WHEN 'R' THEN 'Rejected'
              ELSE 'Waiting' ).
    add_detail( iv_id = '2' iv_step = '2. Well indent approval' iv_status = lv_st
                iv_responsible = get_name( <ls_wi>-approver ) iv_date = <ls_wi>-approve_date
                iv_owner = get_owner( iv_step = '2' iv_bukrs = <ls_wi>-bukrs ) ).

*   3  MDT head
    IF lv_mem_found = abap_true.
      add_detail( iv_id = '3' iv_step = '3. MDT head assigned' iv_status = 'Done'
                  iv_responsible = get_name( <ls_mem>-mdt_head ) iv_date = <ls_mem>-cdate
                iv_owner = get_owner( iv_step = '3' iv_bukrs = <ls_wi>-bukrs ) ).
    ELSE.
      add_detail( iv_id = '3' iv_step = '3. MDT head assigned'
                  iv_status = COND char12( WHEN <ls_wi>-zapprove = 'A' THEN 'Pending' ELSE 'Waiting' )
                iv_owner = get_owner( iv_step = '3' iv_bukrs = <ls_wi>-bukrs ) ).
    ENDIF.

*   4  Members and their final submit (sign-off)
    IF lv_ci_found = abap_true.
      add_detail( iv_id = '4' iv_step = '4. MDT - Civil representative'
                  iv_status = role_status( iv_ci_found = lv_ci_found iv_date = <ls_ci>-civil_rep_date )
                  iv_responsible = get_name( <ls_ci>-civil_rep ) iv_date = <ls_ci>-civil_rep_date ).
      add_detail( iv_id = '4' iv_step = '4. MDT - C&M representative'
                  iv_status = role_status( iv_ci_found = lv_ci_found iv_date = <ls_ci>-cm_rep_date )
                  iv_responsible = get_name( <ls_ci>-cm_rep ) iv_date = <ls_ci>-cm_rep_date ).
      add_detail( iv_id = '4' iv_step = '4. MDT - Logistics representative'
                  iv_status = role_status( iv_ci_found = lv_ci_found iv_date = <ls_ci>-log_rep_date )
                  iv_responsible = get_name( <ls_ci>-log_rep ) iv_date = <ls_ci>-log_rep_date ).
      add_detail( iv_id = '4' iv_step = '4. MDT - LAQ representative'
                  iv_status = role_status( iv_ci_found = lv_ci_found iv_date = <ls_ci>-laq_rep_date )
                  iv_responsible = get_name( <ls_ci>-laq_rep ) iv_date = <ls_ci>-laq_rep_date ).
      add_detail( iv_id = '4' iv_step = '4. MDT - GGS IM representative'
                  iv_status = role_status( iv_ci_found = lv_ci_found iv_date = <ls_ci>-ggs_im_rep_date )
                  iv_responsible = get_name( <ls_ci>-ggs_im_rep ) iv_date = <ls_ci>-ggs_im_rep_date ).
      add_detail( iv_id = '4' iv_step = '4. MDT - Electrical representative'
                  iv_status = role_status( iv_ci_found = lv_ci_found iv_date = <ls_ci>-elec_rep_date )
                  iv_responsible = get_name( <ls_ci>-elec_rep ) iv_date = <ls_ci>-elec_rep_date ).
      add_detail( iv_id = '4' iv_step = '4. MDT - SST representative'
                  iv_status = role_status( iv_ci_found = lv_ci_found iv_date = <ls_ci>-sst_rep_date )
                  iv_responsible = get_name( <ls_ci>-sst_rep ) iv_date = <ls_ci>-sst_rep_date ).
    ELSEIF lv_mem_found = abap_true.
      add_detail( iv_id = '4' iv_step = '4. MDT members (to be filled)'
                  iv_status = COND char12( WHEN <ls_out>-stage_no = 5 THEN 'Pending' ELSE 'Done' )
                iv_owner = get_owner( iv_step = '4' iv_bukrs = <ls_wi>-bukrs ) ).
    ELSE.
      add_detail( iv_id = '4' iv_step = '4. MDT members' iv_status = 'Waiting'
                iv_owner = get_owner( iv_step = '4' iv_bukrs = <ls_wi>-bukrs ) ).
    ENDIF.

*   5  Civil indent
    IF lv_ci_found = abap_true.
      lv_st = SWITCH char12( <ls_ci>-zapprove
                WHEN 'D' THEN 'Draft'
                WHEN 'S' THEN 'Done'
                WHEN 'A' THEN 'Done'
                ELSE 'Draft' ).
      add_detail( iv_id = '5' iv_step = '5. Civil indent submitted' iv_status = lv_st
                  iv_responsible = get_name( <ls_ci>-cname ) iv_date = <ls_ci>-cdate ).
    ELSE.
      add_detail( iv_id = '5' iv_step = '5. Civil indent submitted'
                  iv_status = COND char12( WHEN lv_mem_found = abap_true THEN 'Pending' ELSE 'Waiting' ) ).
    ENDIF.

*   6  Civil indent approval
    IF lv_ci_found = abap_true.
      lv_st = COND char12( WHEN <ls_ci>-zapprove = 'A' THEN 'Done'
                           WHEN <ls_ci>-zapprove = 'S' AND <ls_out>-mdt_done >= gc_mdt_roles
                                AND <ls_ci>-approver IS NOT INITIAL THEN 'Pending'
                           WHEN <ls_ci>-zapprove = 'S' AND <ls_ci>-approver IS INITIAL
                                AND <ls_out>-mdt_done >= gc_mdt_roles THEN 'Done'
                           ELSE 'Waiting' ).
      add_detail( iv_id = '6' iv_step = '6. Civil indent approval' iv_status = lv_st
                  iv_responsible = get_name( <ls_ci>-approver ) iv_date = <ls_ci>-approve_date
                iv_owner = get_owner( iv_step = '6' iv_bukrs = <ls_wi>-bukrs ) ).
    ELSE.
      add_detail( iv_id = '6' iv_step = '6. Civil indent approval' iv_status = 'Waiting'
                iv_owner = get_owner( iv_step = '6' iv_bukrs = <ls_wi>-bukrs ) ).
    ENDIF.

*   7 + 8 + 9  WOJ plan
    IF lv_wj_found = abap_true.
      add_detail( iv_id = '7' iv_step = '7. WOJ plan created' iv_status = 'Done'
                  iv_responsible = get_name( <ls_wj>-cname ) iv_date = <ls_wj>-cdate ).
      lv_st = SWITCH char12( <ls_wj>-zapprove
                WHEN 'A' THEN 'Done'
                WHEN 'S' THEN 'Pending'
                WHEN 'R' THEN 'Rejected'
                ELSE 'Waiting' ).
      add_detail( iv_id = '8' iv_step = '8. WOJ plan approval' iv_status = lv_st
                  iv_responsible = get_name( <ls_wj>-approver ) iv_date = <ls_wj>-approve_date
                iv_owner = get_owner( iv_step = '8' iv_bukrs = <ls_wi>-bukrs ) ).
      add_detail( iv_id = '9' iv_step = '9. Job completed'
                  iv_status = COND char12( WHEN <ls_wj>-job_detail_summ IS NOT INITIAL THEN 'Done'
                                      WHEN <ls_wj>-zapprove = 'A' THEN 'Pending'
                                      ELSE 'Waiting' )
                  iv_date = <ls_wj>-well_compldate ).
    ELSE.
      add_detail( iv_id = '7' iv_step = '7. WOJ plan created'
                  iv_status = COND char12( WHEN <ls_out>-stage_no = 10 THEN 'Pending' ELSE 'Waiting' ) ).
      add_detail( iv_id = '8' iv_step = '8. WOJ plan approval' iv_status = 'Waiting'
                iv_owner = get_owner( iv_step = '8' iv_bukrs = <ls_wi>-bukrs ) ).
      add_detail( iv_id = '9' iv_step = '9. Job completed' iv_status = 'Waiting' ).
    ENDIF.

*   Everybody maintained in ZPSINDENTMAIL for this company code - helps to
*   check the AGENT_ROLE texts used by the mapping in INIT_MAPPING
    IF gc_show_mail_list = abap_true.
      APPEND VALUE #( step = '--- ZPSINDENTMAIL (this company code) ---' ) TO mt_detail.
      LOOP AT mt_mail ASSIGNING FIELD-SYMBOL(<ls_list>).
        IF <ls_list>-bukrs IS NOT INITIAL AND <ls_list>-bukrs <> <ls_wi>-bukrs.
          CONTINUE.
        ENDIF.
        APPEND VALUE #( step         = |   { <ls_list>-agent_role }|
                        responsible  = |{ <ls_list>-pernr ALPHA = OUT } { <ls_list>-ename }|
                        action_owner = <ls_list>-designation ) TO mt_detail.
      ENDLOOP.
    ENDIF.

    TRY.
        cl_salv_table=>factory(
          IMPORTING r_salv_table = DATA(lo_popup)
          CHANGING  t_table      = mt_detail ).
      CATCH cx_salv_msg.
        RETURN.
    ENDTRY.

    DATA(lo_dcols) = lo_popup->get_columns( ).
    lo_dcols->set_optimize( abap_true ).
    TRY.
        lo_dcols->get_column( 'STEP' )->set_long_text( 'Step' ).
        lo_dcols->get_column( 'STATUS' )->set_long_text( 'Status' ).
        lo_dcols->get_column( 'RESPONSIBLE' )->set_long_text( 'Person (done by / assigned)' ).
        lo_dcols->get_column( 'ACTION_OWNER' )->set_long_text( 'Action owner (ZPSINDENTMAIL)' ).
        lo_dcols->get_column( 'EVENT_DATE' )->set_long_text( 'Date' ).
        lo_dcols->get_column( 'REMARK' )->set_long_text( 'Remark' ).
      CATCH cx_salv_not_found.
    ENDTRY.
    lo_popup->get_display_settings( )->set_list_header(
      |Indent { <ls_out>-indent_no ALPHA = OUT } / { <ls_out>-geo_wellno } - { <ls_out>-stage_text }| ).
    lo_popup->set_screen_popup( start_column = 5  end_column = 170
                                start_line   = 3  end_line   = 28 ).
    lo_popup->display( ).
  ENDMETHOD.

  METHOD show_summary.
    DATA: lt_sum TYPE ty_t_sum,
          ls_sum TYPE ty_sum.

    LOOP AT mt_out ASSIGNING FIELD-SYMBOL(<ls_out>).
      CLEAR ls_sum.
      ls_sum-bukrs = <ls_out>-bukrs.
      ls_sum-total = 1.
      CASE <ls_out>-stage.
        WHEN gc_ph_wi.   ls_sum-wi   = 1.
        WHEN gc_ph_mdt.  ls_sum-mdt  = 1.
        WHEN gc_ph_ci.   ls_sum-ci   = 1.
        WHEN gc_ph_woj.  ls_sum-woj  = 1.
        WHEN gc_ph_appr. ls_sum-appr = 1.
        WHEN gc_ph_done. ls_sum-done = 1.
      ENDCASE.
      IF <ls_out>-is_stuck = abap_true.
        ls_sum-stuck = 1.
      ENDIF.
      COLLECT ls_sum INTO lt_sum.
    ENDLOOP.
    SORT lt_sum BY bukrs.

    TRY.
        cl_salv_table=>factory(
          IMPORTING r_salv_table = DATA(lo_popup)
          CHANGING  t_table      = lt_sum ).

        DATA(lo_cols) = lo_popup->get_columns( ).
        lo_cols->set_optimize( abap_true ).
        lo_cols->get_column( 'BUKRS' )->set_long_text( 'Company code' ).
        lo_cols->get_column( 'WI' )->set_long_text( '1 Well indent' ).
        lo_cols->get_column( 'MDT' )->set_long_text( '2 MDT head / members' ).
        lo_cols->get_column( 'CI' )->set_long_text( '3 Civil indent' ).
        lo_cols->get_column( 'WOJ' )->set_long_text( '4 WOJ plan' ).
        lo_cols->get_column( 'APPR' )->set_long_text( 'Fully approved' ).
        lo_cols->get_column( 'DONE' )->set_long_text( 'Completed' ).
        lo_cols->get_column( 'STUCK' )->set_long_text( 'Stuck' ).
        lo_cols->get_column( 'TOTAL' )->set_long_text( 'Total' ).
      CATCH cx_salv_msg cx_salv_not_found.
        RETURN.
    ENDTRY.

    lo_popup->get_display_settings( )->set_list_header( 'Summary by company code' ).
    lo_popup->set_screen_popup( start_column = 15 end_column = 130
                                start_line   = 5  end_line   = 18 ).
    lo_popup->display( ).
  ENDMETHOD.

  METHOD on_double_click.
    show_detail( row ).
  ENDMETHOD.

  METHOD on_added_function.
    CASE e_salv_function.
      WHEN 'ZSUMMARY'.
        show_summary( ).
    ENDCASE.
  ENDMETHOD.

ENDCLASS.

*----------------------------------------------------------------------*
* Selection screen events
*----------------------------------------------------------------------*
INITIALIZATION.
  gv_t_b1 = 'Selection'.
  gv_t_b2 = 'Display options'.
  %_s_bukrs_%_app_%-text = 'Company code'.
  %_s_asset_%_app_%-text = 'Asset'.
  %_s_indno_%_app_%-text = 'Indent No'.
  %_s_well_%_app_%-text  = 'Well No'.
  %_s_cdate_%_app_%-text = 'Indent created on'.
  %_p_stage_%_app_%-text = 'Show only step'.
  %_p_stuck_%_app_%-text = 'Stuck after (days)'.
  %_p_only_%_app_%-text  = 'Show only stuck indents'.

AT SELECTION-SCREEN OUTPUT.
  PERFORM set_stage_list.

FORM set_stage_list.
* Fills the drop-down of the step parameter
  DATA lt_values TYPE vrm_values.

  lt_values = VALUE #( ( key = 'ALL'          text = 'All steps' )
                       ( key = 'WELL_INDENT'  text = '1 Well indent' )
                       ( key = 'MDT_SETUP'    text = '2 MDT head / members' )
                       ( key = 'CIVIL_INDENT' text = '3 Civil indent' )
                       ( key = 'WOJ_PLAN'     text = '4 WOJ plan' )
                       ( key = 'FULLY_APPR'   text = 'Fully approved - job pending' )
                       ( key = 'COMPLETED'    text = 'Completed' ) ).

  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      id     = 'P_STAGE'
      values = lt_values.
ENDFORM.

START-OF-SELECTION.
  DATA(go_dashboard) = NEW lcl_dashboard( ).
  go_dashboard->check_authority( ).
  go_dashboard->fetch_data( ).
  go_dashboard->build_output( ).
  go_dashboard->display( ).
