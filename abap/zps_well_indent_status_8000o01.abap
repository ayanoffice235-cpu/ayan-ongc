*----------------------------------------------------------------------*
***INCLUDE ZPS_WELL_INDENT_STATUS_8000O01.
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Module STATUS_8000 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE status_8000 OUTPUT.
*  MOVE 'SAVE' TO .

  gv_tcode = sy-tcode.

  CLEAR :tab , gs_tab.
  gs_tab-fcode = 'SAVE'.
  APPEND gs_tab TO tab.

  IF sy-uname(3) <> 'CAB' AND sy-uname(3) <> 'CPS' AND sy-uname <> 'SAP_AYAN'.

    IF  gv_tcode = 'ZPSINDENT01'.
      PERFORM Authorization_check.
      gv_operation = 'C'.

    ELSEIF gv_tcode = 'ZPSINDENT02'.
      PERFORM Authorization_check.
      gv_operation = 'U'.

    ELSEIF gv_tcode = 'ZPSINDENT03'.
      PERFORM Authorization_check.
      gv_operation = 'R'.

    ELSEIF gv_tcode = 'ZPSINDENT04'.
      PERFORM Authorization_check.
      gv_operation = 'D'.

    ENDIF.

  ELSE.
    IF  gv_tcode = 'ZPSINDENT01'.
      gv_operation = 'C'.

    ELSEIF gv_tcode = 'ZPSINDENT02'.
      gv_operation = 'U'.

    ELSEIF gv_tcode = 'ZPSINDENT03'.
      gv_operation = 'R'.

    ELSEIF gv_tcode = 'ZPSINDENT04'.
      gv_operation = 'D'.

    ENDIF.
  ENDIF.


  CASE gv_operation.

    WHEN 'C'.
*   gs_tab-fcode = 'CREA'.
*   APPEND gs_tab TO tab.
      DELETE tab WHERE fcode = 'SAVE'.

      gs_tab-fcode = 'DELE'.
      APPEND gs_tab TO tab.

      gs_tab-fcode = 'CHAN'.
      APPEND gs_tab TO tab.

      gs_tab-fcode = 'DISP'.
      APPEND gs_tab TO tab.

    WHEN 'U'.
      DELETE tab WHERE fcode = 'SAVE'.

      gs_tab-fcode = 'CREA'.
      APPEND gs_tab TO tab.

      gs_tab-fcode = 'DELE'.
      APPEND gs_tab TO tab.

      gs_tab-fcode = 'DISP'.
      APPEND gs_tab TO tab.

    WHEN 'D'.

      gs_tab-fcode = 'CREA'.
      APPEND gs_tab TO tab.

      gs_tab-fcode = 'CHAN'.
      APPEND gs_tab TO tab.

      gs_tab-fcode = 'DISP'.
      APPEND gs_tab TO tab.

    WHEN 'R'.

      gs_tab-fcode = 'CREA'.
      APPEND gs_tab TO tab.

      gs_tab-fcode = 'CHAN'.
      APPEND gs_tab TO tab.

      gs_tab-fcode = 'DELE'.
      APPEND gs_tab TO tab.

  ENDCASE.


  IF sy-uname(3) <> 'CPS' AND gv_tcode = 'ZPS_INDENT'.
    MESSAGE : 'You are not authorized for This Tcode ' TYPE 'E'.
  ENDIF.

  SET PF-STATUS 'PF-STATUS' EXCLUDING tab.
  SET TITLEBAR 'TITLE'.


ENDMODULE.
*&---------------------------------------------------------------------*
*& Module STATUS_8001 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE status_8001 OUTPUT.
  CLEAR :tab , gs_tab.

  gs_tab-fcode = 'CREA'.
  APPEND gs_tab TO tab.
  gs_tab-fcode = 'DELE'.
  APPEND gs_tab TO tab.
  gs_tab-fcode = 'CHAN'.
  APPEND gs_tab TO tab.
  gs_tab-fcode = 'DISP'.
  APPEND gs_tab TO tab.

  SET PF-STATUS 'PF-STATUS' EXCLUDING tab.
  SET TITLEBAR 'TITLE' WITH 'Update-'.



  IF gv_operation = 'U'.
    LOOP AT SCREEN.
      IF screen-name = 'CREATE' OR screen-name = 'DELETE'.
        screen-active    = 0.
        screen-invisible = 1.
        MODIFY SCREEN.
      ENDIF.
    ENDLOOP.


  ENDIF.

ENDMODULE.
*&---------------------------------------------------------------------*
*& Form F_approver_auth
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM F_approver_auth .
  IF zps_well_indent-approver IS INITIAL.
    MESSAGE : 'Enter Id of Approver' TYPE 'E'.
  ELSE.
    SELECT SINGLE pernr FROM zpsindentmail
      WHERE pernr = @zps_well_indent-approver
      INTO @DATA(ls_ID).

    IF sy-subrc <> 0.
      MESSAGE : 'This approver does not have authorization to approve indent ' TYPE 'E' DISPLAY LIKE 'I'.
    ENDIF.

  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form New_approver
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM New_approver .

  IF gsc_approver IS INITIAL.
    GSC_approver = zps_well_indent-approver.
  ELSE.
    zps_well_indent-approver =  GSC_approver.
  ENDIF.





ENDFORM.
*&---------------------------------------------------------------------*
*& Form fill_approver
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM fill_approver .

  zps_well_indent-approver = GSC_approver.
  zps_well_indent-zapprove = ''.
  zps_well_indent-approved_remark = ''.

ENDFORM.


*Added from 9000
*----------------------------------------------------------------------*
***INCLUDE ZPS_WELL_INDENT_STATUS_9000O01.
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Module STATUS_9000 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE status_9000 OUTPUT.
* Data l_mode type char20.

*  CLEAR : tab, gs_tab.
*IF GV_OPERATION = 'C'.
**  gs_tab-fcode = 'CREA'.
*  APPEND gs_tab TO tab.
*  gs_tab-fcode = 'DELE'.
*  APPEND gs_tab TO tab.
*  gs_tab-fcode = 'CHAN'.
*  APPEND gs_tab TO tab.
*  gs_tab-fcode = 'DISP'.
*  APPEND gs_tab TO tab.
*
*ENDIF.


*  READ TABLE tab into gs_tab WITH key fcode = 'SAVE'.

  SET PF-STATUS 'PF-STATUS' EXCLUDING tab.

  SET TITLEBAR 'TITLE'.

*if GV_INDENT is not INITIAL.
*
*  ZPS_WELL_INDENT-INDENT_NO = 1.
*  GV_INDENT = 1.
*endif.



  IF gv_number_generated IS INITIAL AND gv_operation = 'C'.

    "  Generate next Indent Number only once per Create session
    SELECT MAX( indent_no )
      INTO gv_indent
      FROM zps_well_indent.

****    IF gv_indent IS INITIAL.
****      gv_indent = 1.
****    ELSE.
****      gv_indent = gv_indent + 1.
****    ENDIF.
    gv_indent = COND #( WHEN gv_indent IS INITIAL THEN 1
                      ELSE gv_indent + 1 ).

    zps_well_indent-indent_no = gv_indent.
    gv_number_generated = 'X'.

  ENDIF.


  IF sy-ucomm = 'BACK' OR sy-ucomm = 'EXIT'.
    LEAVE TO SCREEN 0.
  ENDIF.


  "  Hide DELETE button for Create / Display / Change modes
  IF gv_operation = 'C' OR gv_operation = 'R' OR gv_operation = 'U'.
    LOOP AT SCREEN.
      IF screen-name = 'DELETE'.
        screen-active    = 0.
        screen-invisible = 1.
        MODIFY SCREEN.
      ENDIF.
    ENDLOOP.
  ENDIF.
  "  Hide Indent No field on Create
  IF gv_operation = 'C'.
    LOOP AT SCREEN.
      IF screen-group1 = 'IND'.
        screen-active    = 0.
        screen-invisible = 1.
        MODIFY SCREEN.
      ENDIF.
    ENDLOOP.
  ENDIF.


ENDMODULE.

*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Module STATUS_0110 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE status_0110 OUTPUT.

  "  Make entire subscreen read-only for Display and Delete modes
  IF gv_operation = 'R' OR GV_Operation = 'D'.
    LOOP AT SCREEN.
      IF screen-name <> 'READ'.
        screen-input = 0.
        MODIFY SCREEN.
      ENDIF.
    ENDLOOP.
  ENDIF.

  DATA(lv_count) = zps_well_indent-curr_perf_cnt.
  DATA(lv_count_post) = zps_well_indent-post_perf_cnt.


  LOOP AT SCREEN.

    "  Checkbox-driven editable fields
    CASE screen-name.
      WHEN 'GSC_POST_RES_LAYER'.
        IF cb_layer = 'X'.
          screen-input = 1.
        ELSE.
          screen-input = 0.
          gsc_post_res_layer = gsc_curr_res_layer.
        ENDIF.
        MODIFY SCREEN.

      WHEN 'ZPS_WELL_INDENT-POST_PERF_CNT'.
        IF cb_intrvl = 'X'.
          screen-input = 1.
        ELSE.
          screen-input = 0.
          IF gv_operation = 'C'.
            zps_well_indent-post_perf_cnt = ZPS_well_indent-curr_perf_cnt.
          ENDIF.
        ENDIF.
        MODIFY SCREEN.

*      WHEN 'ZPS_WELL_INDENT-POST_PERF_INTV'.
*        IF cb_p_intrvl = 'X'.
*          screen-input = 1.
*        ELSE.
*          screen-input = 0.
*          zps_well_indent-post_perf_intv =  zps_well_indent-curr_perf_intv.
*        ENDIF.
*        MODIFY SCREEN.

      WHEN 'ZPS_WELL_INDENT-TVD_TARG_REF'.
        IF cb_target = 'X'.
          screen-input = 1.
        ELSE.
          screen-input = 0.
          zps_well_indent-tvd_targ_ref = ZPS_well_indent-tvd_pres_ref.
        ENDIF.
        MODIFY SCREEN.

    ENDCASE.

    IF lv_count IS NOT INITIAL.
      CASE screen-group1.
        WHEN 'R1'.
          screen-active = COND #( WHEN lv_count >= 1 THEN 1 ELSE 0 ).
          screen-invisible = 0.
        WHEN 'R2'.
          screen-active = COND #( WHEN lv_count >= 2 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'R3'.
          screen-active = COND #( WHEN lv_count >= 3 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'R4'.
          screen-active = COND #( WHEN lv_count >= 4 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'R5'.
          screen-active = COND #( WHEN lv_count >= 5 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'R6'.
          screen-active = COND #( WHEN lv_count >= 6 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'R7'.
          screen-active = COND #( WHEN lv_count >= 7 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'R8'.
          screen-active = COND #( WHEN lv_count >= 8 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'R9'.
          screen-active = COND #( WHEN lv_count >= 9 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'R10'.
          screen-active = COND #( WHEN lv_count >= 10 THEN 1 ELSE 0 ).
          screen-invisible = 0.

      ENDCASE.
      MODIFY SCREEN.
    ELSE.
      CASE screen-group1.
        WHEN 'R1'.
          screen-invisible = 1.
          screen-active    = 0.
        WHEN 'R2'.
          screen-invisible = 1.
          screen-active    = 0.
        WHEN 'R3'.
          screen-invisible = 1.
          screen-active    = 0.
        WHEN 'R4'.
          screen-invisible = 1.
          screen-active    = 0.
        WHEN 'R5'.
          screen-invisible = 1.
          screen-active    = 0.
        WHEN 'R6'.
          screen-invisible = 1.
          screen-active    = 0.
        WHEN 'R7'.
          screen-invisible = 1.
          screen-active    = 0.
        WHEN 'R8'.
          screen-invisible = 1.
          screen-active    = 0.
        WHEN 'R9'.
          screen-invisible = 1.
          screen-active    = 0.
        WHEN 'R10'.
          screen-invisible = 1.
          screen-active    = 0.
      ENDCASE.
      MODIFY SCREEN.
    ENDIF.
* count casing size value from case1 to case10
    IF GV_INT_CASING_Count IS INITIAL.
      IF gv_operation = 'R' OR gv_operation = 'U' OR  gv_operation = 'D'.
        IF zps_well_indent-intr_csg_size1 IS NOT INITIAL.
          GV_INT_CASING_Count += 1.
        ENDIF.
        IF zps_well_indent-intr_csg_size2 IS NOT INITIAL.
          GV_INT_CASING_Count += 1.
        ENDIF.
        IF zps_well_indent-intr_csg_size3 IS NOT INITIAL.
          GV_INT_CASING_Count += 1.
        ENDIF.
        IF zps_well_indent-intr_csg_size4 IS NOT INITIAL.
          GV_INT_CASING_Count += 1.
        ENDIF.
        IF zps_well_indent-intr_csg_size5 IS NOT INITIAL.
          GV_INT_CASING_Count += 1.
        ENDIF.
        IF zps_well_indent-intr_csg_size6 IS NOT INITIAL.
          GV_INT_CASING_Count += 1.
        ENDIF.
        IF zps_well_indent-intr_csg_size7 IS NOT INITIAL.
          GV_INT_CASING_Count += 1.
        ENDIF.
        IF zps_well_indent-intr_csg_size8 IS NOT INITIAL.
          GV_INT_CASING_Count += 1.
        ENDIF.
        IF zps_well_indent-intr_csg_size9 IS NOT INITIAL.
          GV_INT_CASING_Count += 1.
        ENDIF.
        IF zps_well_indent-intr_csg_size10 IS NOT INITIAL.
          GV_INT_CASING_Count += 1.
        ENDIF.
      ENDIF.
      GV_INT_CASING_Count -=  1.
    ENDIF.




* logic for intermediate casing field
    IF GV_INT_CASING_Count IS NOT INITIAL.
      CASE screen-group1.
        WHEN 'I1'.
          screen-active = COND #( WHEN GV_INT_CASING_Count >= 1 THEN 1 ELSE 0 ).
          screen-invisible = 0.
        WHEN 'I2'.
          screen-active = COND #( WHEN GV_INT_CASING_Count >= 2 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'I3'.
          screen-active = COND #( WHEN GV_INT_CASING_Count >= 3 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'I4'.
          screen-active = COND #( WHEN GV_INT_CASING_Count >= 4 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'I5'.
          screen-active = COND #( WHEN GV_INT_CASING_Count >= 5 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'I6'.
          screen-active = COND #( WHEN GV_INT_CASING_Count >= 6 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'I7'.
          screen-active = COND #( WHEN GV_INT_CASING_Count >= 7 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'I8'.
          screen-active = COND #( WHEN GV_INT_CASING_Count >= 8 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'I9'.
          screen-active = COND #( WHEN GV_INT_CASING_Count >= 9 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'I10'.
          screen-active = COND #( WHEN GV_INT_CASING_Count >= 10 THEN 1 ELSE 0 ).
          screen-invisible = 0.

      ENDCASE.
      MODIFY SCREEN.
    ELSE.
      CASE screen-group1.
        WHEN 'I1'.
          screen-invisible = 1.
          screen-active    = 0.
        WHEN 'I2'.
          screen-invisible = 1.
          screen-active    = 0.
        WHEN 'I3'.
          screen-invisible = 1.
          screen-active    = 0.
        WHEN 'I4'.
          screen-invisible = 1.
          screen-active    = 0.
        WHEN 'I5'.
          screen-invisible = 1.
          screen-active    = 0.
        WHEN 'I6'.
          screen-invisible = 1.
          screen-active    = 0.
        WHEN 'I7'.
          screen-invisible = 1.
          screen-active    = 0.
        WHEN 'I8'.
          screen-invisible = 1.
          screen-active    = 0.
        WHEN 'I9'.
          screen-invisible = 1.
          screen-active    = 0.
        WHEN 'I10'.
          screen-invisible = 1.
          screen-active    = 0.
      ENDCASE.
      MODIFY SCREEN.
    ENDIF.


*   check for detaill action button

    CASE screen-name.
      WHEN 'ZPS_WELL_INDENT-CLRD_DEPTH'.

        IF cb_clr_depth = 'X'.
          screen-input = 1.
        ELSE.
          screen-input = 0.
          zps_well_indent-clrd_depth = gv_p_depth.
        ENDIF.
        MODIFY SCREEN.

      WHEN 'ZPS_WELL_INDENT-INIT_COMPL_DT'.
        IF cb_inc_date = 'X'.
          screen-input = 1.
        ELSE.
          screen-input = 0.
          zps_well_indent-init_compl_dt = gv_p_inc_date.
        ENDIF.
        MODIFY SCREEN.

      WHEN 'ZPS_WELL_INDENT-WELL_DRILL_DT'.
        IF cb_drill_date = 'X'.
          screen-input = 1.
        ELSE.
          screen-input = 0.
          zps_well_indent-well_drill_dt =  gv_p_drill_date.
        ENDIF.
        MODIFY SCREEN.
    ENDCASE.

    IF lv_count_post IS NOT INITIAL OR zps_well_indent-post_perf_cnt IS NOT INITIAL.
      IF lv_count_post IS INITIAL.
* Valid only for the Create operation.
* For Update, Read, or Delete operations, the data is read from the database.
        IF gv_operation = 'C'.
          lv_count_post = zps_well_indent-post_perf_cnt.
        ENDIF.
      ENDIF.
      CASE screen-group1.
        WHEN 'P1'.
          screen-active = COND #( WHEN lv_count_post >= 1 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'P2'.
          screen-active = COND #( WHEN lv_count_post >= 2 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'P3'.
          screen-active = COND #( WHEN lv_count_post >= 3 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'P4'.
          screen-active = COND #( WHEN lv_count_post >= 4 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'P5'.
          screen-active = COND #( WHEN lv_count_post >= 5 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'P6'.
          screen-active = COND #( WHEN lv_count_post >= 6 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'P7'.
          screen-active = COND #( WHEN lv_count_post >= 7 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'P8'.
          screen-active = COND #( WHEN lv_count_post >= 8 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'P9'.
          screen-active = COND #( WHEN lv_count_post >= 9 THEN 1 ELSE 0 ).
          screen-invisible = 0.

        WHEN 'P10'.
          screen-active = COND #( WHEN lv_count_post >= 10 THEN 1 ELSE 0 ).
          screen-invisible = 0.
      ENDCASE.

      MODIFY SCREEN.

    ELSE.

      CASE screen-group1.
        WHEN 'P1'.
          screen-invisible = 1.
          screen-active    = 0.

        WHEN 'P2'.
          screen-invisible = 1.
          screen-active    = 0.

        WHEN 'P3'.
          screen-invisible = 1.
          screen-active    = 0.

        WHEN 'P4'.
          screen-invisible = 1.
          screen-active    = 0.

        WHEN 'P5'.
          screen-invisible = 1.
          screen-active    = 0.

        WHEN 'P6'.
          screen-invisible = 1.
          screen-active    = 0.

        WHEN 'P7'.
          screen-invisible = 1.
          screen-active    = 0.

        WHEN 'P8'.
          screen-invisible = 1.
          screen-active    = 0.

        WHEN 'P9'.
          screen-invisible = 1.
          screen-active    = 0.

        WHEN 'P10'.
          screen-invisible = 1.
          screen-active    = 0.


      ENDCASE.

      MODIFY SCREEN.

    ENDIF.



  ENDLOOP.

ENDMODULE.


* added from
*----------------------------------------------------------------------*
***INCLUDE ZPS_WELL_INDENT_USER_COMMANI02.
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_8000  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE user_command_8000 INPUT.

  CLEAR : ok_CODE.
  ok_code =  sy-ucomm.

** to set the PF Status.
  IF sy-uname(3) <> 'CPS' AND sy-uname <> 'SAP_AYAN'.
    " CPS user ka logic

    IF |{ sy-uname }| CO '0123456789 '.


      SELECT SINGLE bukrs , ename FROM
      pa0001
      INTO @DATA(ls_pa0001)
      WHERE pernr = @sy-uname .


      IF sy-subrc <> 0.
        MESSAGE : 'You are not valid user' TYPE 'E'.
      ENDIF.

      Gv_user_bukrs = ls_pa0001-bukrs.

    ELSE.

      MESSAGE : 'You are not valid user' TYPE 'E'.
    ENDIF.
*    gv_name = ls_pa0001-ename.
  ENDIF.


  IF ok_code = 'BACK'.
    LEAVE TO SCREEN 0.
  ELSEIF ok_code = 'EXIT'.
    LEAVE TO SCREEN 0.
  ENDIF.
  IF ok_code = 'CREA'.
    gv_operation = 'C'.
    CLEAR tab.
    REFRESH tab.
    gs_tab-fcode = 'CREA'.
    APPEND gs_tab TO tab.
    gs_tab-fcode = 'DELE'.
    APPEND gs_tab TO tab.
    gs_tab-fcode = 'CHAN'.
    APPEND gs_tab TO tab.
    gs_tab-fcode = 'DISP'.
    APPEND gs_tab TO tab.
    CALL SCREEN 9000.
  ELSEIF ok_code = 'DELE'.
    gv_operation = 'D'.

    CLEAR tab.
    REFRESH tab.
    gs_tab-fcode = 'CREA'.
    APPEND gs_tab TO tab.
    gs_tab-fcode = 'DELE'.
    APPEND gs_tab TO tab.
    gs_tab-fcode = 'CHAN'.
    APPEND gs_tab TO tab.
    gs_tab-fcode = 'DISP'.
    APPEND gs_tab TO tab.
    gs_tab-fcode = 'SAVE'.
    APPEND gs_tab TO tab.
    CALL SCREEN 9000.
  ELSEIF ok_code = 'DISP'.
    gv_operation = 'R'.
    CLEAR tab.
    REFRESH tab.
    gs_tab-fcode = 'CREA'.
    APPEND gs_tab TO tab.
    gs_tab-fcode = 'DELE'.
    APPEND gs_tab TO tab.
    gs_tab-fcode = 'CHAN'.
    APPEND gs_tab TO tab.
    gs_tab-fcode = 'DISP'.
    APPEND gs_tab TO tab.
    gs_tab-fcode = 'SAVE'.
    APPEND gs_tab TO tab.
    CALL SCREEN 9000.
  ELSEIF ok_code = 'CHAN'.
    gv_operation = 'U'.
    CLEAR tab.
    REFRESH tab.
    gs_tab-fcode = 'CREA'.
    APPEND gs_tab TO tab.
    gs_tab-fcode = 'DELE'.
    APPEND gs_tab TO tab.
    gs_tab-fcode = 'CHAN'.
    APPEND gs_tab TO tab.
    gs_tab-fcode = 'DISP'.
    APPEND gs_tab TO tab.
    CALL SCREEN 9000.
  ENDIF.


ENDMODULE.

*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_8001  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE user_command_8001 INPUT.

*  PERFORM Fetch_indent_data.
*
*  PERFORM f_UPDATE_DATA.



ENDMODULE.
