*&---------------------------------------------------------------------*
*& Include          ZPS_WELL_INDENT_F01
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Form fill_offshore_dropdown
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM fill_offshore_dropdown .

**
  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      id     = 'ZPS_WELL_INDENT-REQ_RIG_TYPE'
      values = gt_offshore.



ENDFORM.
*&---------------------------------------------------------------------*
*& Form fill_onland_dropdown
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM fill_onland_dropdown .

  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      id     = 'ZPS_WELL_INDENT-REQ_RIG_TYPE'
      values = gt_onland.


ENDFORM.

*&---------------------------------------------------------------------*
*& Form f_DROPDOWN_FOR_JOB
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM f_DROPDOWN_FOR_JOB .
*1
*This is for JOb primary secondary and all.
  CHECK gv_dropdown <> 'X'.
  gv_dropdown = 'X'.


  "----------------------------------------------------------------------
  "  1. Job dropdowns: WOJ Objective / Primary / Secondary / Tertiary /
  "     Tentative Job Plan / Previous WO Objective
  "----------------------------------------------------------------------

  SELECT mstcode
         code_desc
   FROM zpswomst
   INTO TABLE gt_objective
   WHERE mstgrp = 'WOJOB'.

*  DATA lv_text TYPE char35.
  IF sy-subrc = 0.
    REFRESH lt_values.
    LOOP AT gt_objective INTO gs_objective.
      CLEAR ls_value.
      ls_value-key  = gs_objective-mstcode.
      ls_value-text = gs_objective-code_desc.

      "  Strip 'WO - ' prefix for cleaner display text
      IF ls_value-text CP 'WO -*'.
        REPLACE FIRST OCCURRENCE OF 'WO - ' IN ls_value-text WITH ''.
      ENDIF.

      TRANSLATE ls_value-key  TO UPPER CASE. CONDENSE ls_value-key.
      TRANSLATE ls_value-text TO UPPER CASE. CONDENSE ls_value-text.
      APPEND ls_value TO lt_values.
    ENDLOOP.

    DATA(lt_job_fields) = VALUE vrm_ids(
      ( 'GSC_WOJ_OBJECTIVE'  )
      ( 'GSC_PRIMARY_JOB'    )
      ( 'GSC_SECONDARY_JOB'  )
      ( 'GSC_TERTIARY_JOB'   )
      ( 'GSC_TENT_JOB_PLAN'  )
      ( 'GSC_PRE_WOJ_OBJ'    )
    ).
    LOOP AT lt_job_fields INTO DATA(lv_job_field).
      CALL FUNCTION 'VRM_SET_VALUES'
        EXPORTING
          id     = lv_job_field
          values = lt_values.
    ENDLOOP.
  ENDIF.




  "----------------------------------------------------------------------
  "  2. WOJ Priority dropdown (static values)
  "----------------------------------------------------------------------
  IF gv_fix_flag = abap_false.
    gv_fix_flag = abap_true.
    gt_woj_priority = VALUE #(
      ( key = 'VERY HIGH' text = 'Very High' )
      ( key = 'HIGH'      text = 'High'      )
      ( key = 'MEDIUM'    text = 'Medium'    )
      ( key = 'LOW'       text = 'Low'       )
    ).
    CALL FUNCTION 'VRM_SET_VALUES'
      EXPORTING
        id     = 'ZPS_WELL_INDENT-WOJ_PRIORITY'
        values = gt_woj_priority.
  ENDIF.

  CLEAR ls_value.
  "----------------------------------------------------------------------
  "  3. Completion Type dropdown (from master table ZPSWOMST)
  "----------------------------------------------------------------------

  SELECT mstcode AS key, code_desc AS text
    FROM zpswomst
    WHERE mstgrp = 'COMPLETION'
    INTO CORRESPONDING FIELDS OF TABLE @gt_completion_type.

  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      id     = 'ZPS_WELL_INDENT-COMPL_TYPE'
      values = gt_completion_type.


  "----------------------------------------------------------------------
  "  4. Completion Detail dropdown (static values)
  "----------------------------------------------------------------------
  gt_comletion_dtl = VALUE #(
    ( key = 'SSWP'  text = 'Single String with Packer'                              )
    ( key = 'SSNP'  text = 'Single String without Packer (Natural Flow/Open)'       )
    ( key = 'DSLS'  text = 'Dual String (Long String Only)'                          )
    ( key = 'DSSS'  text = 'Dual String (Short String Only)'                         )
    ( key = 'DSBA'  text = 'Dual String (Both Strings Active)'                       )
    ( key = 'COMM'  text = 'Commingled Production (Multiple Zones into One String)'  )
    ( key = 'SELP'  text = 'Selective Production (Via Sliding Side Door/SSD)'        )
    ( key = 'SRP'   text = 'Artificial Lift: SRP (Sucker Rod Pump)'                  )
    ( key = 'GLV'   text = 'Artificial Lift: Gas Lift (GLV/Mandrels)'                )
    ( key = 'ESP'   text = 'Artificial Lift: ESP (Electric Submersible Pump)'        )
    ( key = 'PCP'   text = 'Artificial Lift: PCP (Progressive Cavity Pump)'          )
    ( key = 'PLGB'  text = 'Plugged Back (Lower Zone Isolated by Cement/Bridge Plug)')
    ( key = 'TLC'   text = 'Tubing-less Completion (Production Through Casing)'      )
  ).
  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      id     = 'ZPS_WELL_INDENT-COMPL_DETAIL'
      values = gt_comletion_dtl.


  CLEAR ls_value.
  CLEAR gt_onland.

  "----------------------------------------------------------------------
  "  5. Rig Type dropdowns: onland and offshore (built once, used later
  "     by FILL_OFFSHORE_DROPDOWN / FILL_ONLAND_DROPDOWN per well location)
  "----------------------------------------------------------------------
  gt_onland = VALUE #(
    ( key = 'ROTARY' text = 'Rotary'     )
    ( key = 'NONROT' text = 'Non-Rotary' )
  ).

  gt_offshore = VALUE #(
    ( key = 'DEEP'    text = 'Deep Water'    )
    ( key = 'SHALLOW' text = 'Shallow Water' )
  ).


  CLEAR :  ls_value.



  "----------------------------------------------------------------------
  "  6. Well Type domain values (needed for code#text in UPDATE mode)
  "----------------------------------------------------------------------
  CALL FUNCTION 'DD_DOMVALUES_GET'
    EXPORTING
      domname        = 'ZWELLTYPE'
      text           = 'X'
      langu          = sy-langu
    TABLES
      dd07v_tab      = gt_domvalues
    EXCEPTIONS
      wrong_textflag = 1
      OTHERS         = 2.






ENDFORM.
*&---------------------------------------------------------------------*
*& Form Fetch_indent_data
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM Fetch_indent_data .

  IF zps_well_indent-geo_wellno IS NOT INITIAL AND gsc_indent_no IS NOT INITIAL.
    IF gv_operation = 'U' OR gv_operation = 'D'.

      IF sy-uname(3) = 'CPS' OR sy-uname = 'SAP_AYAN'.
        SELECT SINGLE *
        FROM zps_well_indent
        WHERE geo_wellno = zps_well_indent-geo_wellno
        AND indent_no = gsc_indent_no
        AND deletion <> 'X'
         AND zapprove = 'R'.

      ELSE.
        SELECT SINGLE *
        FROM zps_well_indent
        WHERE geo_wellno = zps_well_indent-geo_wellno
        AND indent_no = gsc_indent_no
        AND deletion <> 'X'
         AND zapprove = 'R'
          AND bukrs = GV_user_bukrs.
      ENDIF.

      IF sy-subrc <> 0.
        MESSAGE : 'The indent cannot be open either its in approval process or approved or not belong to your company code .' TYPE 'E' DISPLAY LIKE 'I'.
      ENDIF.

    ELSEIF gv_operation = 'R'.


      SELECT SINGLE *
        FROM zps_well_indent
        WHERE geo_wellno = zps_well_indent-geo_wellno
        AND indent_no = gsc_indent_no
        AND deletion <> 'X'.
    ENDIF.

    IF sy-subrc = 0.

      PERFORM New_approver.

      PERFORM convert_code_to_desc.



* Fetch well header data
      SELECT SINGLE
        location
        FROM zps_wellmast
        WHERE geo_wellno = @zps_well_indent-geo_wellno
        INTO @DATA(lv_location).



      IF gv_drpdown_flag = abap_false.
        gv_drpdown_flag = abap_true.
        IF lv_location = 'L'.

          CALL FUNCTION 'VRM_SET_VALUES'
            EXPORTING
              id     = 'ZPS_WELL_INDENT-REQ_RIG_TYPE'
              values = gt_onland.

        ELSEIF lv_location = 'O'.

          CALL FUNCTION 'VRM_SET_VALUES'
            EXPORTING
              id     = 'ZPS_WELL_INDENT-REQ_RIG_TYPE'
              values = gt_offshore.

        ENDIF.
      ENDIF.

    ELSE.
      MESSAGE 'data not Found for This well no and Indent No' TYPE 'E'.
      LEAVE TO SCREEN 0.
    ENDIF.

*    ENDIF.  " check for update

  ELSE.
    IF ( zps_well_indent-geo_wellno IS  INITIAL OR gsc_indent_no IS INITIAL ) AND sy-ucomm = 'SAVE'.
      MESSAGE : 'Please Enter Well no and Indent No.' TYPE 'I'.
    ENDIF.
  ENDIF.


ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_UPDATE_DATA
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM f_UPDATE_DATA .
  CLEAR ok_code.
  ok_code = sy-ucomm.
  CASE  ok_code.
    WHEN 'SAVE'.
      " Pehle desc # code convert karo
      PERFORM convert_desc_to_code.
      " Phir DB mein save karo
      PERFORM save_well_indent.
    WHEN 'EXIT' OR 'BACK'.
      LEAVE TO SCREEN 0.

  ENDCASE.




ENDFORM.
*&---------------------------------------------------------------------*
*& Form convert_desc_to_code
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM convert_desc_to_code .

  zps_well_indent-woj_objective = gsc_woj_objective.
  zps_well_indent-primary_job = gsc_primary_job.
  zps_well_indent-Secondary_Job = GSC_Secondary_Job.
  zps_well_indent-Tertiary_Job = GSC_Tertiary_Job.
  zps_well_indent-tent_job_plan = gsc_tent_job_plan.
  CLEAR ls_value.
  READ TABLE lt_values INTO ls_value WITH KEY text = gsc_pre_woj_obj.
  IF sy-subrc = 0.
    zps_well_indent-prev_wo_obj = ls_value-key.
  ELSE.
    zps_well_indent-prev_wo_obj = gsc_pre_woj_obj.
  ENDIF.


  "--------------------------------------------------------------------
  " 7. CURR_PROD_MODE  (DB Table: oiu_pr_pmcd_tx)
  "    desc # prd_mth_cd
  "--------------------------------------------------------------------


  IF  gsc_production_mode IS NOT INITIAL.
    SELECT SINGLE prd_mth_cd
      FROM oiu_pr_pmcd_tx
      WHERE prd_mth_de = @gsc_production_mode
      INTO @zps_well_indent-curr_prod_mode.
    IF sy-subrc <> 0.
      MESSAGE |This { gsc_production_mode } production does not exist| TYPE 'I'.
      RETURN.
    ENDIF.
  ENDIF.
  "--------------------------------------------------------------------
  " 8. post_PROD_MODE  (DB Table: oiu_pr_pmcd_tx)
  "    code  # prd_mth_cd
  "--------------------------------------------------------------------

  IF gsc_production_mode_post IS NOT INITIAL.
    SELECT SINGLE prd_mth_cd
    FROM oiu_pr_pmcd_tx
    WHERE prd_mth_de = @gsc_production_mode_post
    INTO @zps_well_indent-post_prod_mode.
    IF sy-subrc <> 0.
      MESSAGE |This { gsc_production_mode_post } does not exist| TYPE 'I'.
      RETURN.
    ENDIF.
  ENDIF.

  "--------------------------------------------------------------------
  " 9. Post_res_layer  (DB Table: oiu_pr_resrv)
  "    code # resrv
  "--------------------------------------------------------------------
  IF gsc_post_res_layer IS NOT INITIAL.
    SELECT SINGLE resrv, res_name , shtxt
    FROM oiu_pr_resrv
     WHERE res_name = @gsc_post_res_layer  OR shtxt =  @gsc_post_res_layer
     INTO @DATA(lv_res_code_post).

    IF lv_res_code_post IS NOT INITIAL.
      zps_well_indent-post_res_layer = lv_res_code_post-resrv.
    ELSE.
      MESSAGE |This { gsc_post_res_layer } does not exist| TYPE 'I'.
      RETURN.
    ENDIF.
  ENDIF.

  "--------------------------------------------------------------------
  " 10. CURR_RES_LAYER  (DB Table: oiu_pr_resrv)
  "    desc # resrv code
  "--------------------------------------------------------------------
  IF gsc_curr_res_layer IS NOT INITIAL.
    SELECT SINGLE resrv, res_name , shtxt
   FROM oiu_pr_resrv
    WHERE res_name = @gsc_curr_res_layer  OR shtxt =  @gsc_curr_res_layer
    INTO @DATA(lv_res_code_curr).

    IF lv_res_code_curr IS NOT INITIAL.
      zps_well_indent-curr_res_layer = lv_res_code_curr-resrv.
    ELSE.
      MESSAGE |This { gsc_curr_res_layer } does not exist| TYPE 'I'.
      RETURN.
    ENDIF.

  ENDIF.
  "--------------------------------------------------------------------
  " 11. PRES_PROD_STAT  (Domain values: gt_domvalues_mth reverse)
  "--------------------------------------------------------------------
*  IF gt_domvalues_mth IS NOT INITIAL.
*    READ TABLE gt_domvalues_mth INTO gs_domvalue_mth
*      WITH KEY ddtext = gsc_production_status.
*    IF sy-subrc = 0.
*      zps_well_indent-pres_prod_stat = gs_domvalue_mth-domvalue_l.
*    ENDIF.
*  ENDIF.
  "--------------------------------------------------------------------
  " 12. well_profile  (Domain values: gt_domvalues-text)
  "--------------------------------------------------------------------
  IF  Gt_domvalues IS NOT INITIAL.
    READ TABLE Gt_domvalues INTO gs_domvalue WITH KEY ddtext = gsc_well_type.
    IF sy-subrc = 0.
      zps_well_indent-well_profile = gs_domvalue-domvalue_l.
    ENDIF.
  ENDIF.
  "--------------------------------------------------------------------
  " 13. completion well type   (DB Table: zpswomst)
  "    desc # mstcode and desc
  "--------------------------------------------------------------------
  IF gt_completion_type IS NOT INITIAL.
    READ TABLE gt_completion_type INTO DATA(gs_completion_type) WITH KEY text = zps_well_indent-compl_type.
    IF sy-subrc = 0.
      zps_well_indent-compl_type = gs_completion_type-key.
    ENDIF.
  ENDIF.


ENDFORM.
*&---------------------------------------------------------------------*
*& Form save_well_indent
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM save_well_indent .

  IF zps_well_indent-geo_wellno IS NOT INITIAL
   AND gsc_indent_no IS NOT INITIAL.
    zps_well_indent-laeda = sy-datum.
    zps_well_indent-aenam = sy-uname.
    UPDATE zps_well_indent FROM zps_well_indent.


    IF sy-subrc = 0.
      COMMIT WORK.
*      trigger workflow
      DATA(lo_wf) = NEW zcl_well_indent_wf( iv_indent_no = zps_well_indent-indent_no ).
      lo_wf->raise_created(
      EXPORTING
        im_indent_no = zps_well_indent-indent_no
       ).

      IF gs_indent_store IS NOT INITIAL.
        UPDATE zps_indent_store FROM gs_indent_store.
        IF sy-subrc = 0.
          COMMIT WORK.
        ENDIF.
      ENDIF.

      MESSAGE | { zps_well_indent-geo_wellno } updated successfully | TYPE 'S'.

*      PERFORM CLear_workarea_table.


    ELSE.
      ROLLBACK WORK.
      MESSAGE 'Record not found or update failed.' TYPE 'E'.
    ENDIF.
  ENDIF.


ENDFORM.
*&---------------------------------------------------------------------*
*& Form Insert_data
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM Insert_data .
  IF zps_well_indent IS NOT INITIAL AND zps_well_indent-geo_wellno IS NOT INITIAL.
    zps_well_indent-cname  = sy-uname.
    zps_well_indent-cdate  = sy-datum.

    INSERT zps_well_indent FROM zps_well_indent.
    IF sy-subrc = 0.
      COMMIT WORK.
      PERFORM F_workflow_trigger.


      IF gs_indent_store IS NOT INITIAL.
        INSERT zps_indent_store FROM gs_indent_store.
        COMMIT WORK.
      ENDIF.

*      PERFORM F_send_mail_to_team.

      MESSAGE |indent No { zps_well_indent-indent_no } and Well No { zps_well_indent-geo_wellno } Saved successfully | TYPE 'S'.

      CLEAR:
        zps_well_indent-geo_wellno,
        zps_well_indent,
        gv_indent,
        gv_number_generated.
      CLEAR:
            gv_well_comple_num,
            gsc_woj_objective,
            gsc_primary_job,
            gsc_secondary_job,
            gsc_tertiary_job,
            gsc_tent_job_plan,
            gsc_production_mode,
            gsc_production_mode_post,
            gsc_production_status,
            gsc_pre_woj_obj,
            gsc_curr_res_layer,
            gsc_post_res_layer,
            gsc_indent_no,
            zps_well_indent,
            gt_domvalues,
            gt_offshore,
            gt_woj_priority,
            gt_comletion_dtl,
            gt_completion_type,
            gt_domvalues_mth,
            gt_onland,
            gt_woj_priority,
            OK_code,
            gsc_well_type,
            gsc_geo_wellno,
            GV_dropdown_req,
            gv_current_doc,
            GSC_Uploaded.
      RETURN.

    ENDIF.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form convert_code_to_desc
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM convert_code_to_desc .



  gsc_woj_objective =   zps_well_indent-woj_objective .
  gsc_primary_job =   zps_well_indent-primary_job .
  GSC_Secondary_Job = zps_well_indent-secondary_job.
  GSC_Tertiary_Job = zps_well_indent-tertiary_job.
  gsc_tent_job_plan =  zps_well_indent-tent_job_plan.
*  zps_well_indent-curr_prod_mode =  gsc_production_mode.
  GSC_PRODuction_status = zps_well_indent-pres_prod_stat..
  gsc_pre_woj_obj = zps_well_indent-prev_wo_obj.




*-----------------new
*--------------------------------------------------------------------*
* Current Production Mode
*--------------------------------------------------------------------*
  CLEAR gs_productionmode.

  SELECT SINGLE prd_mth_cd prd_mth_de
    FROM oiu_pr_pmcd_tx
    INTO gs_productionmode
    WHERE prd_mth_cd = zps_well_indent-curr_prod_mode.

  IF sy-subrc = 0.
    gsc_production_mode = gs_productionmode-prd_mth_de.
  ENDIF.

*--------------------------------------------------------------------*
* Post Production Mode
*--------------------------------------------------------------------*
  CLEAR gs_productionmode.

  SELECT SINGLE prd_mth_cd prd_mth_de
    FROM oiu_pr_pmcd_tx
    INTO gs_productionmode
    WHERE prd_mth_cd = zps_well_indent-post_prod_mode.

  IF sy-subrc = 0.
    gsc_production_mode_post = gs_productionmode-prd_mth_de.
  ENDIF.


*--------------------------------------------------------------------*
* Production Status
*--------------------------------------------------------------------*
  READ TABLE gt_domvalues_mth INTO gs_domvalue_mth
       WITH KEY domvalue_l = zps_well_indent-pres_prod_stat.

  IF sy-subrc = 0.
    gsc_production_status = gs_domvalue_mth-ddtext.
  ENDIF.

*--------------------------------------------------------------------*
* Current Reservoir Layer
*--------------------------------------------------------------------*
  SELECT SINGLE res_name ,shtxt
    FROM oiu_pr_resrv
    INTO @DATA(lv_res_desc)
    WHERE resrv = @zps_well_indent-curr_res_layer.

  IF lv_res_desc IS NOT INITIAL.

    IF lv_res_desc-res_name IS NOT INITIAL.
      gsc_curr_res_layer = lv_res_desc-res_name.
    ELSE.
      gsc_curr_res_layer = lv_res_desc-shtxt.
    ENDIF.

  ENDIF.

*--------------------------------------------------------------------*
* Post Reservoir Layer
*--------------------------------------------------------------------*
  SELECT SINGLE res_name , shtxt
    FROM oiu_pr_resrv
    INTO @DATA(lv_res_desc_post)
    WHERE resrv = @zps_well_indent-post_res_layer.

  IF sy-subrc = 0.

    IF lv_res_desc_post-res_name IS NOT INITIAL.
      gsc_post_res_layer = lv_res_desc_post-res_name.
    ELSE.
      gsc_post_res_layer = lv_res_desc_post-shtxt.
    ENDIF.

  ENDIF.

*--------------------------------------------------------------------*
* Well Profile
*--------------------------------------------------------------------*
  IF gt_domvalues IS NOT INITIAL.
    READ TABLE gt_domvalues INTO gs_domvalue
         WITH KEY domvalue_l = zps_well_indent-well_profile.

    IF sy-subrc = 0.
      gsc_well_type = gs_domvalue-ddtext.
    ENDIF.
  ENDIF.
*--------------------------------------------------------------------*
* Completion Type
*--------------------------------------------------------------------*
  IF gt_completion_type IS NOT INITIAL.
    READ TABLE gt_completion_type INTO DATA(gs_completion_type)
         WITH KEY key = zps_well_indent-compl_type.

    IF sy-subrc = 0.
      zps_well_indent-compl_type = gs_completion_type-text.
    ENDIF.
  ENDIF.

*  IF gt_domvalues_status IS NOT INITIAL.
*
*    READ TABLE gt_domvalues_status INTO gs_domvalue_status
*       WITH KEY domvalue_l = zps_well_indent-pres_prod_stat.
*    IF sy-subrc = 0.
*      gsc_production_status = gs_domvalue-ddtext.
*    ENDIF."
*
*  ENDIF.

  SELECT SINGLE spras,
      status_cd,
      status_de
      FROM oiu_pr_wc_sts_tx
      WHERE spras = @sy-langu AND
      status_cd = @zps_well_indent-pres_prod_stat
      INTO @DATA(lv_desc_status).

  IF sy-subrc = 0.
    gsc_production_status = lv_desc_status-status_de.
  ENDIF. "
*          zps_well_indent-pres_prod_stat = ls_Prod_wcvd-status_cd.

* assign date so if user want to change he can change and back to previous so it c=get
  IF gv_operation = 'U' OR gv_operation = 'R' OR gv_operation = 'D'.
    gv_p_drill_date = zps_well_indent-well_drill_dt.
    gv_p_inc_date = zps_well_indent-init_compl_dt.
    gv_p_depth  = zps_well_indent-clrd_depth.
  ENDIF.


ENDFORM.
*&---------------------------------------------------------------------*
*& Form Authorization_check
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM Authorization_check .

  CALL FUNCTION 'AUTHORITY_CHECK_TCODE'
    EXPORTING
      tcode  = gv_tcode
    EXCEPTIONS
      ok     = 1
      not_ok = 2
      OTHERS = 3.

  IF sy-subrc <> 1.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form Fetch_well_header
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM Fetch_well_header .
  DATA : ls_Well_header TYPE zps_wellmast.
  IF zps_well_indent-geo_wellno  IS NOT INITIAL.
    IF gv_pre_well_no <> zps_well_indent-geo_wellno.
      gs_zps_well_indent-geo_wellno = zps_well_indent-geo_wellno.
      gv_flag = abap_true.  "pass abap true means we have to fetch data
* Fetch well header data

      IF sy-uname(3) = 'CPS' OR sy-uname = 'SAP_AYAN'.
        SELECT SINGLE
          wellid ,
          bukrs ,
          location,
          project,
          ctrlproj,
          platform ,
          well_field,
          water_dep ,
          well_type ,
          latdeg ,
          latmin ,
          latsec ,
          latdir,
          londeg,
          lonmin,
          lonsec,
          londir,
          slatdeg_ep,
          slatmin_ep,
          slatsec_ep,
          slatdir_ep,
          slondeg_ep,
          slonmin_ep,
          slonsec_ep,
          slondir_ep
          FROM zps_wellmast
          WHERE geo_wellno = @zps_well_indent-geo_wellno
          INTO CORRESPONDING FIELDS OF @ls_well_header.
      ELSE.
        SELECT SINGLE
         wellid ,
         bukrs ,
         location,
         project,
         ctrlproj,
         platform ,
         well_field,
         water_dep ,
         well_type ,
         latdeg ,
         latmin ,
         latsec ,
         latdir,
         londeg,
         lonmin,
         lonsec,
         londir,
         slatdeg_ep,
         slatmin_ep,
         slatsec_ep,
         slatdir_ep,
         slondeg_ep,
         slonmin_ep,
         slonsec_ep,
         slondir_ep
         FROM zps_wellmast
         WHERE geo_wellno = @zps_well_indent-geo_wellno
*                  Begin of added new condtion
         AND Bukrs = @Gv_user_bukrs
*                  end of added new condition
         INTO CORRESPONDING FIELDS OF @ls_well_header.


      ENDIF.

      IF sy-subrc <> 0.
        MESSAGE e000(zps_indent).
      ELSE.




        IF ls_well_header-location <> 'O'.
          ls_well_header-water_dep = 0.
        ENDIF.

* Fetch well class
        SELECT eff_to_dt , wl_class_cd   FROM oiu_pr_wcvd
          WHERE wl_no = @zps_well_indent-geo_wellno
          INTO TABLE @DATA(LT_well_class).
*
        IF sy-subrc = 0 AND LT_well_class IS NOT INITIAL.
          SORT LT_well_class BY eff_to_dt DESCENDING.
*
          READ TABLE LT_well_class INTO DATA(ls_well_class) INDEX 1.
          IF sy-subrc = 0.
            SELECT SINGLE wl_class_de FROM  oiu_pr_wlcls_tx
              INTO  @DATA(lv_well_cls_desc)
              WHERE  wl_class_cd = @ls_well_class-wl_class_cd AND spras = @sy-langu.

            IF sy-subrc = 0.
              zps_well_indent-well_class = lv_well_cls_desc.
            ENDIF.
          ENDIF.
        ENDIF.


*      fill screen field
        zps_well_indent-wellid = ls_well_header-wellid.
        zps_well_indent-asset  = ls_well_header-project.
        IF zps_well_indent-asset IS INITIAL.
          zps_well_indent-asset = ls_well_header-ctrlproj.
        ENDIF.
        zps_well_indent-platform = ls_well_header-platform.
        ZPS_well_indent-well_field = ls_well_header-well_field.
        zps_well_indent-water_dep = ls_well_header-water_dep.
        zps_well_indent-water_dep = ls_well_header-water_dep.


        CALL FUNCTION 'DD_DOMVALUES_GET'
          EXPORTING
            domname        = 'ZWELLTYPE'
            text           = 'X'
            langu          = sy-langu
          TABLES
            dd07v_tab      = Gt_domvalues
          EXCEPTIONS
            wrong_textflag = 1
            OTHERS         = 2.


        READ TABLE gt_domvalues INTO gs_domvalue
             WITH KEY domvalue_l = ls_well_header-well_type.

        IF sy-subrc = 0.
          gsc_well_type = gs_domvalue-ddtext.

        ENDIF.
        zps_well_indent-well_profile = ls_well_header-well_type.
        GS_zps_well_indent-well_profile = ls_well_header-well_type.


*concatination of latitude and logntitue

        DATA(lv_latitude) =
        |{ ls_well_header-latdeg }deg { ls_well_header-latmin }' { ls_well_header-latsec }" { ls_well_header-latdir }|.

        DATA(lv_longitude) =
        |{ ls_well_header-londeg }deg { ls_well_header-lonmin }' { ls_well_header-lonsec }" { ls_well_header-londir }|.

        zps_well_indent-surf_lat = lv_latitude.
        zps_well_indent-surf_lon = lv_longitude.

*Epinet latitude and longtitute

        DATA(lv_latitude_EP) =
        |{ ls_well_header-slatdeg_ep }deg { ls_well_header-slatmin_ep }' { ls_well_header-slatsec_ep }" { ls_well_header-slatdir_ep }|.

        DATA(lv_longitude_EP) =
        |{ ls_well_header-slondeg_ep }deg { ls_well_header-slonmin_ep }' { ls_well_header-slonsec_ep }" { ls_well_header-slondir_ep }|.

        zps_well_indent-surf_lat_EPNET = lv_latitude_EP.
        zps_well_indent-surf_lon_EPNET = lv_longitude_EP.


        IF gv_drpdown_flag = abap_false. " to prevent
          gv_drpdown_flag = abap_true.
          IF ls_well_header-location = 'O'.
            PERFORM fill_offshore_dropdown.
          ELSEIF ls_well_header-location = 'L'.
            PERFORM fill_onland_dropdown.
          ENDIF.
        ENDIF.


        SELECT SINGLE  wellid,
              bukrs,
              project,
              geo_wellno
          FROM
          zps_geowellh
          WHERE geo_wellno = @zps_well_indent-geo_wellno
          INTO @DATA(ls_geowellh) .
        IF sy-subrc = 0.
          gv_bukrs = ls_geowellh-bukrs.
          zps_well_indent-asset = ls_geowellh-project.
          zps_well_indent-bukrs = ls_geowellh-bukrs.
        ELSE.

          SELECT SINGLE  wellid,
                bukrs,
                project,
                geo_wellno
            FROM
            zps_geowellh
            WHERE wellid = @zps_well_indent-geo_wellno
            INTO @DATA(ls_geowellh_2) .

          IF sy-subrc = 0.
            gv_bukrs = ls_geowellh_2-bukrs.
            zps_well_indent-asset = ls_geowellh_2-project.
            zps_well_indent-bukrs = ls_geowellh_2-bukrs.
          ELSE.
            SELECT SINGLE
               wellid,
               bukrs,
*              project,
               geo_wellno
           FROM
           zps_geowell
           WHERE geo_wellno = @zps_well_indent-geo_wellno
           INTO @DATA(ls_geowell) .

            IF sy-subrc = 0.
              gv_bukrs = ls_geowell-bukrs.
              zps_well_indent-bukrs = ls_geowell-bukrs.
*          zps_well_indent-asset = ls_geowellh-project.
            ENDIF.
          ENDIF.

        ENDIF.

        IF gv_bukrs IS INITIAL.
          gv_bukrs = ls_well_header-bukrs.
          zps_well_indent-bukrs = ls_well_header-bukrs.
        ENDIF.

        gv_pre_well_no = zps_well_indent-geo_wellno.

*      ELSE.
*
*        gv_flag = abap_false.
*
*      ENDIF.
      ENDIF.
    ELSE.
      gv_flag = abap_false.
    ENDIF.


  ENDIF.


ENDFORM.
*&---------------------------------------------------------------------*
*& Form Fetch_Completion_Details
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM Fetch_Completion_Details .
  IF zps_well_indent-geo_wellno IS NOT INITIAL.
    IF gv_flag = abap_true.

      SELECT ph_no, ph_to , ph_size, pl_ppf, pl_type ,  at_fl
        FROM zps_csg_drl
        INTO TABLE @DATA(lt_details)
        WHERE wellid = @zps_well_indent-wellid.
*            AND ACT = 'DR*'.


      IF sy-subrc <> 0.
        MESSAGE : i002(zps_indent).
      ELSE.


        SORT Lt_details BY ph_no ASCENDING.
        READ TABLE lt_details INTO DATA(ls_Details) INDEX 1.
        IF sy-subrc = 0.
          zps_well_indent-surf_csg_size  = ls_Details-ph_size.
          CLEAR ls_Details .
        ENDIF.

        DATA: lv_comp TYPE string.
        FIELD-SYMBOLS: <fs_field> TYPE char10.
* add intermediate row values
        CLEAR gv_int_casing_count.
        LOOP AT lt_details INTO DATA(ls_ph_size).

          IF ls_ph_size-ph_size IS NOT INITIAL.
            gv_int_casing_count = gv_int_casing_count + 1.
            IF gv_int_casing_count = 1.
              CONTINUE.
            ELSE.
*always fill value -1 becouse intermediate casing start 2 to last second if i put = gv_cas no
*when field display from 1 but casing value display from 2 from table
*            we are skip first and last row
              lv_comp = |INTR_CSG_SIZE{ gv_int_casing_count - 1  }|.

              ASSIGN COMPONENT lv_comp
                     OF STRUCTURE zps_well_indent
                     TO <fs_field>.

              IF sy-subrc = 0.
                <fs_field> = ls_ph_size-ph_size.
              ENDIF.
            ENDIF.

          ENDIF.
        ENDLOOP.

*      remove last row item dairect
        lv_comp = |INTR_CSG_SIZE{ gv_int_casing_count  }|.

        ASSIGN COMPONENT lv_comp
               OF STRUCTURE zps_well_indent
               TO <fs_field>.

        IF sy-subrc = 0.
          <fs_field> = ''.
        ENDIF.
        gv_int_casing_count = gv_int_casing_count - 2.





*      IF GV_INT_CASING_Count IS NOT INITIAL.
*        GV_INT_CASING_Count = GV_INT_CASING_Count - 2.
*      ENDIF .


        SORT lt_details BY ph_no DESCENDING.
        LOOP AT lt_details INTO ls_details
             WHERE ph_size CP '*LIN*'.
          zps_well_indent-liner_size = ls_details-ph_size.
          EXIT.
        ENDLOOP.

        CLEAR ls_Details.
        READ TABLE lt_details INTO ls_Details INDEX 1.

        IF sy-subrc = 0.
          zps_well_indent-clrd_depth = ls_details-ph_to.
          gv_p_depth =  ls_details-ph_to.   " for untick
          zps_well_indent-prod_csg_size = ls_details-ph_size.
          zps_well_indent-prod_csg_wght = ls_details-pl_ppf.
          zps_well_indent-prod_csg_grade = ls_details-pl_type.
        ENDIF.

        SORT lt_details BY at_fl DESCENDING.
        CLEAR ls_details.
        READ TABLE lt_details INTO ls_details INDEX 1.
        IF sy-subrc = 0.
          zps_well_indent-float_cllr_dpt = ls_details-at_fl.
        ENDIF.

        SELECT wellid,  wc_date , rel_date , act
          FROM zps_well_dates
          WHERE wellid = @zps_well_indent-wellid
          AND act LIKE 'DR%'
          INTO TABLE @DATA(lt_Well_date).

        SORT lt_Well_date BY Wc_date DESCENDING.
        READ TABLE lt_well_date INTO DATA(ls_well_date) INDEX 1.
        IF sy-subrc = 0.
          zps_well_indent-init_compl_dt = ls_well_date-wc_date.
          gv_p_inc_date = ls_well_date-wc_date.
          CLEAR ls_well_date.
        ENDIF.




        IF sy-subrc = 0.
          SORT lt_Well_date BY act DESCENDING.
          READ TABLE lt_Well_date INTO ls_well_date INDEX 1 .
          IF sy-subrc = 0.
            IF ls_well_date-wc_date IS INITIAL.
              zps_well_indent-well_drill_dt = ls_well_date-rel_date.
              gv_p_drill_date = ls_well_date-rel_date.
            ELSE.
              zps_well_indent-well_drill_dt = ls_well_date-wc_date.
              gv_p_drill_date = ls_well_date-wc_date.
            ENDIF.
          ENDIF.

        ENDIF.
*      logic for tubbing size
        SELECT wowldno
          FROM zpswo_well_H
          WHERE geo_wellno = @zps_well_indent-geo_wellno
          INTO TABLE @DATA(lt_wowldno).

        IF lt_wowldno  IS NOT INITIAL.
          SORT lt_wowldno BY wowldno DESCENDING.
          READ TABLE lt_wowldno INTO DATA(ls_wowldno) INDEX 1.
          IF sy-subrc = 0.


            SELECT SINGLE d_acactive
              FROM zpswo_well_I
              WHERE wowldno = @ls_wowldno-wowldno
              INTO @DATA(lv_d_acactive).

            IF sy-subrc = 0.
              SELECT SINGLE code_desc
                FROM zpswomst
                WHERE mstcode = @lv_d_acactive
                AND mstgrp = 'TUBING' INTO @DATA(lv_tubing_size).

              IF sy-subrc = 0.
                zps_well_indent-tubing_size = lv_tubing_size.
              ENDIF.
            ENDIF.
          ENDIF.

        ENDIF.
*     end of logic for tubbing size

      ENDIF.
    ENDIF.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form Fetch_production_status
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM Fetch_production_status .
*  fetching Production status Data
  IF zps_well_indent-geo_wellno IS NOT INITIAL.
    IF GV_flag = abap_true.

      zps_well_indent-post_well_class = zps_well_indent-well_class.
*



      SELECT
        wl_no, WC_no,
        eff_from_dt ,
        eff_to_dt ,
        prd_mth_cd,
        status_cd
        FROM oiu_pr_wcvd
*      WHERE wl_no     = @zps_well_indent-wellid
        WHERE wl_no     = @zps_well_indent-geo_wellno
        INTO TABLE @DATA(lt_Prod_wcvd).

      IF sy-subrc = 0.

        SORT lt_Prod_wcvd BY  eff_to_dt DESCENDING.
        READ TABLE Lt_prod_wcvd INTO DATA(ls_prod_wcvd) INDEX 1.

        IF sy-subrc = 0.


          gv_well_comple_num = ls_prod_wcvd-wc_no.

          SELECT SINGLE spras,
              status_cd,
              status_de
              FROM oiu_pr_wc_sts_tx
              WHERE spras = @sy-langu AND
              status_cd = @ls_prod_wcvd-status_cd
              INTO @DATA(lv_desc_status).

          IF sy-subrc = 0.
            gsc_production_status = lv_desc_status-status_de.
          ENDIF. "
          zps_well_indent-pres_prod_stat = ls_Prod_wcvd-status_cd.

          IF sy-subrc = 0.
            IF ls_prod_wcvd-status_cd = 'PD'
            OR ls_prod_wcvd-status_cd = 'IJ'
            OR ls_prod_wcvd-status_cd = 'DS'
            OR ls_prod_wcvd-status_cd = 'DW'.


              SELECT SINGLE prd_mth_cd , prd_mth_de
                FROM oiu_pr_pmcd_tx
                WHERE prd_mth_cd = @ls_prod_wcvd-prd_mth_cd
                INTO @DATA(lv_desc_mode).

              IF sy-subrc = 0.
                gsc_production_mode = lv_desc_mode-prd_mth_de.
              ELSE.
                gsc_production_mode = ls_prod_wcvd-prd_mth_cd.
              ENDIF. "
              zps_well_indent-curr_prod_mode = ls_prod_wcvd-prd_mth_cd.

*        GS_zps_well_indent-well_profile = ls_well_header-well_type.


            ENDIF. "
          ENDIF.

          REFRESH gt_domvalues.
          CLEAR gs_domvalue.
          REFRESH gt_domvalues_status.

          CALL FUNCTION 'DD_DOMVALUES_GET'
            EXPORTING
              domname        = 'OIU_PRD_MTH_CD' "OIU_WC_STATUS_CD
              text           = 'X'
              langu          = sy-langu
            TABLES
              dd07v_tab      = Gt_domvalues_status
            EXCEPTIONS
              wrong_textflag = 1
              OTHERS         = 2.

          IF sy-subrc = 0.

            READ TABLE Gt_domvalues_status INTO Gs_domvalue_status
              WITH KEY domvalue_l = ls_prod_wcvd-status_cd.
            IF sy-subrc = 0.
              gsc_production_status = Gs_domvalue_status-ddtext.
            ENDIF."


          ENDIF."



          zps_well_indent-pres_prod_stat = ls_prod_wcvd-status_cd.


*Reason for non - flow  This field logic has been written in workover summary screen
*        SELECT
*           eff_from_date ,
*           wc_dwn_rsn_cd ,
*           wc_dwn_rsn_de
*          FROM zpra_downtime
*          WHERE wl_no = @zps_well_indent-wellid
*          AND wc_NO = @ls_prod_wcvd-wc_no
*          INTO TABLE @DATA(lt_downtime).
**        into @data(Lt_PRA_downtime)
*
*        IF sy-subrc = 0.
*          SORT lt_downtime BY eff_from_date DESCENDING.
*          READ TABLE lt_downtime INTO DATA(ls_downtime) INDEX 1.
*          IF sy-subrc = 0.
*            Zps_well_indent-reas_non_flow = ls_downtime-wc_dwn_rsn_de.  "
*          ENDIF.


*
*        ENDIF.


* after getting welcompletion no we will fetch other data for production status
          SELECT wl_no, wc_no,
                 test_dt,
                 oc_u, oc ,
                 water_u , water,
                 dur_hrs ,
                 gas_u , gas ,
                 net_gas_u, net_gas
            FROM oiu_pr_wctst
           INTO TABLE @DATA(LT_wctst)
            WHERE wl_no = @zps_well_indent-wellid AND wc_NO = @ls_prod_wcvd-wc_no.

          IF sy-subrc = 0.
            SORT lt_wctst BY test_dt.
            READ TABLE lt_wctst INTO DATA(ls_wctst) INDEX 1.
            IF sy-subrc = 0.
              IF ls_wctst-dur_hrs > 0.
                " Last Oil Rate (TPD)
                DATA(lv_LAST_OIL_RATE) = ( ls_wctst-oc / ls_wctst-dur_hrs ) * 24.

                " Water Rate Per Day
                DATA(lV_WATER_RATE_PDAY) = ( ls_wctst-water / ls_wctst-dur_hrs ) * 24.

                " Last Gas Rate (m3/day)
                DATA(lv_net_gas_rate) = ( ls_wctst-net_gas / ls_wctst-dur_hrs ) * 24.

                " Last Liquid Rate)
                DATA(lv_last_liquid_rate) = lv_LAST_OIL_RATE + lV_WATER_RATE_PDAY.

                "------------------------------------------
                " Last Water Cut %
                "------------------------------------------
                IF ( ls_wctst-oc + ls_wctst-water ) > 0.

                  DATA(lv_water_cut) =  ( ls_wctst-water /  ( ls_wctst-oc + ls_wctst-water ) ) * 100.
                  zps_WELL_INDENT-last_watercut = lv_water_cut.

                ENDIF.



                zps_WELL_INDENT-last_liq_rate = lv_last_liquid_rate.
                zps_WELL_INDENT-last_oil_rate = lv_last_oil_rate.
                zps_WELL_INDENT-last_gas_rate = lv_net_gas_rate.
                zps_well_indent-oc_u   =        ls_wctst-oc_U.
                zps_well_indent-gas_u  =        ls_wctst-gas_u.

*            zps_WELL_INDENT

              ENDIF."
            ENDIF. "
          ENDIF."
        ENDIF. "
      ENDIF. "
    ENDIF. "
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form Fetch_resorviour_information
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM Fetch_resorviour_information .
  IF zps_well_indent-geo_wellno IS NOT INITIAL.
    IF gv_flag = abap_true.
      IF gv_well_comple_num IS NOT INITIAL.


        SELECT SINGLE wl_no ,
               wc_no,
               resrv
          FROM oiu_pr_wc
          WHERE wl_no = @zps_well_indent-geo_wellno AND wc_no = @gv_well_comple_num
          INTO @DATA(lv_res_layer).

        IF sy-subrc = 0.
*           zps_well_indent- = LV_RES_LAYER-resrv.

          SELECT SINGLE res_name , shtxt
           FROM oiu_pr_resrv
            WHERE resrv = @lv_res_layer-resrv
            INTO @DATA(lv_res_desc).
          IF sy-subrc = 0.
            IF lv_res_desc-res_name IS NOT INITIAL.
              gsc_curr_res_layer = lv_res_desc-res_name.
            ELSE.
              gsc_curr_res_layer = lv_res_desc-shtxt.
            ENDIF.

          ENDIF.

          zps_well_indent-curr_res_layer = lv_res_layer-resrv.



        ENDIF.

      ENDIF.

    ENDIF.

  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form Fetch_workover_summary
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM Fetch_workover_summary .
  IF zps_well_indent-geo_wellno IS NOT INITIAL.
    IF gv_flag = abap_true.   "START GV_FLAG

      DATA: lt_fields TYPE TABLE OF vrm_id,
            lv_field  TYPE vrm_id.



*  Fetching
      SELECT wellid , wellname , geo_wellno , act, wc_date, rel_date
        FROM zps_well_dates
        INTO TABLE @DATA(lt_well_dates)
        WHERE wellid = @ZPS_well_indent-wellid AND act  LIKE 'WO%'.

      IF sy-subrc = 0.
        SORT lt_well_dates BY act DESCENDING.
        READ TABLE Lt_well_dates INTO DATA(ls_well_dates) INDEX 1.
        IF sy-subrc = 0.
          IF ls_well_dates-wc_date IS INITIAL.
            zps_well_indent-prev_wo_dt = ls_well_dates-rel_date.
          ELSE.
            zps_well_indent-prev_wo_dt = ls_well_dates-Wc_date.
          ENDIF.
          CONDENSE ls_well_dates-wellname.
          zps_well_indent-link_prev_wbs =   ls_well_dates-wellname.
        ENDIF.
      ENDIF.

*  fetching ceasure date and non-flow reason
      DATA lv_comp_num  TYPE char5.
      lv_comp_num = gv_well_comple_num.
      IF lv_comp_num+0(1) = '0'.
        lv_comp_num = lv_comp_num+1.
      ENDIF.

      SELECT wl_no , wc_no , wc_dwn_rsn_de , cesase_dt_from
        FROM ZPRAWELLCEASE_f
        WHERE Bukrs = @GV_bukrs AND wl_no = @zps_well_indent-wellid AND ( wc_no = @lv_comp_num OR wc_no = @gv_well_comple_num )
        INTO TABLE @DATA(LT_wellCease).

      IF sy-subrc = 0.



        SORT LT_wellCease BY cesase_dt_from DESCENDING.
        READ TABLE LT_wellCease INTO DATA(ls_wellCease) INDEX 1.
        IF sy-subrc = 0.
          zps_well_indent-reas_non_flow = ls_wellCease-wc_dwn_rsn_de.
          ZPS_well_indent-ceasure_dt   = ls_wellCease-cesase_dt_from.
        ENDIF.
      ENDIF.


* Fetch Anticipate objective and primary secondary tent and tritary
*dropdown

*    Logic  for Sick well Catefory


      SELECT doc_no,
             buzei,
             bukrs,
             wellid,
             wellno,
             ceasure_dt,
             zps_wellabccat
             FROM zps_lkdpotn
        WHERE
        Bukrs = @gv_bukrs
        AND wellid = @zps_well_indent-geo_wellno
        AND wellno = @gv_well_comple_num
        INTO  TABLE @DATA(lt_ps_LKDPOTN).

      IF sy-subrc = 0.
        SORT  lt_ps_LKDPOTN BY ceasure_dt DESCENDING.
        READ TABLE lt_ps_lkdpotn INTO DATA(ls_ps_lkdpotn) INDEX 1.
        IF sy-subrc = 0.
          zps_well_indent-sick_well_cat = ls_ps_lkdpotn-zps_wellabccat.
        ENDIF.
      ENDIF.
* fetch Previous Workover Obective field Data
      SELECT  wellid,
          wo_plandt,
          docu_no,
          plan_type
      FROM zps_woplan
    WHERE wellid = @zps_well_indent-geo_wellno
    INTO TABLE @DATA(lt_plan).
      IF sy-subrc = 0.
        SORT lt_plan BY wo_plandt DESCENDING.
        READ TABLE lt_plan INTO DATA(ls_plan) INDEX 1.
        IF sy-subrc = 0.
          CLEAR ls_value.
          READ TABLE LT_VALUEs INTO lS_value WITH KEY  key = ls_plan-plan_type.
          IF sy-subrc = 0.
            gsc_pre_woj_obj = ls_value-text.

*          zps_well_indent-prev_wo_obj = ls_plan-plan_type.
          ENDIF.

        ENDIF.
      ENDIF.

* create a field name list

    ENDIF.   " END GV_FLAG



    zps_well_indent-woj_objective = gsc_woj_objective.
    zps_well_indent-primary_job = gsc_primary_job.
    zps_well_indent-Secondary_Job = GSC_Secondary_Job.
    zps_well_indent-Tertiary_Job = GSC_Tertiary_Job.
    zps_well_indent-tent_job_plan = gsc_tent_job_plan.
    CLEAR ls_value.
    READ TABLE lt_values INTO ls_value WITH KEY text = gsc_pre_woj_obj.
    IF sy-subrc = 0.
      zps_well_indent-prev_wo_obj = ls_value-key.
    ELSE.
      zps_well_indent-prev_wo_obj = gsc_pre_woj_obj.
    ENDIF.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form FIll_ALL_DATA
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM FIll_ALL_DATA .
*  IF zps_well_indent-geo_wellno IS NOT INITIAL.
*    zps_well_indent-woj_objective =  gsc_woj_objective.
*    zps_well_indent-primary_job =  gsc_primary_job.
*    zps_well_indent-secondary_job =  GSC_Secondary_Job.
*    zps_well_indent-tertiary_job =  GSC_Tertiary_Job.
*    zps_well_indent-tent_job_plan =  gsc_tent_job_plan.
**  zps_well_indent-curr_prod_mode =  gsc_production_mode.
*    zps_well_indent-pres_prod_stat =  GSC_PRODuction_status.
*    zps_well_indent-prev_wo_obj =  gsc_pre_woj_obj.
**  zps_well_indent-curr_res_layer =  gsc_curr_res_layer.
*  ENDIF.

**  zps_well_indent-woj_objective =  gsc_woj_objective.
**  zps_well_indent-primary_job =  gsc_primary_job.
**  zps_well_indent-secondary_job =  GSC_Secondary_Job.
**  zps_well_indent-tertiary_job =  GSC_Tertiary_Job.
**  zps_well_indent-tent_job_plan =  gsc_tent_job_plan.
***  zps_well_indent-curr_prod_mode =  gsc_production_mode.
**  zps_well_indent-pres_prod_stat =  GSC_PRODuction_status.
***  zps_well_indent-prev_wo_obj =  gsc_pre_woj_obj.
***  zps_well_indent-curr_res_layer =  gsc_curr_res_layer.


ENDFORM.
*&---------------------------------------------------------------------*
*& Form Delete_indent_record
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM Delete_indent_record .


*  write code for deletion
  IF zps_well_indent IS NOT INITIAL AND zps_well_indent-geo_wellno IS NOT INITIAL AND gsc_indent_no IS NOT INITIAL.
*    DELETE zps_well_indent FROM zps_well_indent.
*    new code for deletion

    DATA: lv_answer TYPE c LENGTH 1,
          lv_text1  TYPE string,
          lv_text2  TYPE string.

    lv_text1 = 'Are you sure you want to delete this record?'.
    lv_text2 = 'This action cannot be undone.'.
    " -------------------------------------------------------
    " STEP 1: Show Confirmation Popup
    " -------------------------------------------------------
    CALL FUNCTION 'POPUP_TO_CONFIRM'
      EXPORTING
        titlebar              = 'Confirm Delete'
        text_question         = lv_text1
        text_button_1         = 'Yes, Delete'     " Button 1
        text_button_2         = 'Cancel'           " Button 2
        default_button        = '2'                " Default = Cancel (safer)
        display_cancel_button = ' '                " Hide 3rd Cancel button
      IMPORTING
        answer                = lv_answer.         " '1' = Yes, '2' = No/Cancel

    IF lv_answer = 1.
      zps_well_indent-deletion = 'X'.
      MODIFY zps_well_indent FROM zps_well_indent.
*    end of new code
      IF sy-subrc = 0.
        COMMIT WORK AND WAIT.
        MESSAGE | { zps_well_indent-geo_wellno } Deleted successfully | TYPE 'S'.

        CLEAR:
          zps_well_indent,
          zps_well_indent-geo_wellno ,
          gv_indent,
          gv_number_generated.
        CLEAR:
            gv_well_comple_num,
            gsc_woj_objective,
            gsc_primary_job,
            gsc_secondary_job,
            gsc_tertiary_job,
            gsc_tent_job_plan,
            gsc_production_mode,
            gsc_production_mode_post,
            gsc_production_status,
            gsc_pre_woj_obj,
            gsc_curr_res_layer,
            gsc_post_res_layer,
            gsc_indent_no,
            zps_well_indent,
            gt_domvalues,
            gt_offshore,
            gt_woj_priority,
            gt_comletion_dtl,
            gt_completion_type,
            gt_domvalues_mth,
            gt_onland,
            gt_woj_priority,
            gsc_well_type,
              gsc_geo_wellno.
      ELSE.
        ROLLBACK WORK.
        MESSAGE 'Record not found or update failed.' TYPE 'E'.
      ENDIF.
    ELSE.
      " User clicked Cancel - do nothing
      MESSAGE 'Delete action cancelled.' TYPE 'I'.

    ENDIF.
  ELSE.
    MESSAGE : 'Please Enter Well No and Indent No' TYPE 'I'.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_browse_and_upload
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM f_browse_and_upload .
  DATA: lt_files TYPE filetable,
        lv_rc    TYPE i,
        lt_bin   TYPE STANDARD TABLE OF x255.

  TYPES: BEGIN OF ty_doc_payload,
           file_name    TYPE string,
           mime_type    TYPE string,
           file_size    TYPE i,
           file_content TYPE string,   " Base64 encoded content
           upload_date  TYPE string,
           upload_time  TYPE string,
         END OF ty_doc_payload.
*         lv_base64  type string.
  DATA : lv_xstring     TYPE xstring,
         lv_base64      TYPE string,
         lv_json        TYPE string,
         lv_filename    TYPE string,
         lv_extension   TYPE string,
         lv_filelength  TYPE i,
         lt_bin_data    TYPE solix_tab,
         ls_payload     TYPE ty_doc_payload,
         lv_response    TYPE string,
         lv_status_code TYPE i,
         lv_reason      TYPE string,
         lv_rev         TYPE string,
         lv_ext_rev     TYPE string.

  cl_gui_frontend_services=>file_open_dialog(
    CHANGING file_table = lt_files
             rc         = lv_rc
    EXCEPTIONS OTHERS = 1 ).

  CHECK lines( lt_files ) > 0.
  gv_filename = lt_files[ 1 ]-filename.

  cl_gui_frontend_services=>gui_upload(
    EXPORTING filename   = gv_filename
              filetype   = 'BIN'
    IMPORTING filelength = gv_filelen
    CHANGING  data_tab   = lt_bin ).

  CALL FUNCTION 'SCMS_BINARY_TO_XSTRING'
    EXPORTING
      input_length = gv_filelen
    IMPORTING
      buffer       = gv_xstring
    TABLES
      binary_tab   = lt_bin.

  IF sy-subrc <> 0.
    MESSAGE 'XSTRING conversion failed' TYPE 'E'.
    RETURN.
  ENDIF.

*-------------------- STEP 3: XSTRING ko Base64 string mein encode karo --------------------
  lv_base64 = cl_http_utility=>encode_x_base64( gv_xstring ).
  lv_rev     = reverse( gv_filename ).

  TRY.
      lv_ext_rev = substring_before( val = lv_rev sub = '.' ).   " "xtpp" milega (reversed)
    CATCH cx_sy_strg_par_val.
      lv_ext_rev = ''.
  ENDTRY.

  lv_extension = to_upper( reverse( lv_ext_rev ) ).
*-------------------- STEP 4: MIME type  determine by extension --------------------
*  lv_extension = to_upper( substring_after( val = lv_rev  sub = '.' ) ).

  DATA(lv_mime_type) = SWITCH string( lv_extension
                          WHEN 'PDF'  THEN 'application/pdf'
                          WHEN 'JPG'  THEN 'image/jpeg'
                          WHEN 'JPEG' THEN 'image/jpeg'
                          WHEN 'PNG'  THEN 'image/png'
                          WHEN 'GIF'  THEN 'image/gif'
                          WHEN 'BMP'  THEN 'image/bmp'
                          WHEN 'TIF'  THEN 'image/tiff'
                          WHEN 'TIFF' THEN 'image/tiff'
                          WHEN 'DOC'  THEN 'application/msword'
                          WHEN 'DOCX' THEN 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
                          WHEN 'XLS'  THEN 'application/vnd.ms-excel'
                          WHEN 'XLSX' THEN 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
                          WHEN 'PPT'  THEN 'application/vnd.ms-powerpoint'
                          WHEN 'PPTX' THEN 'application/vnd.openxmlformats-officedocument.presentationml.presentation'
                          WHEN 'TXT'  THEN 'text/plain'
                          ELSE             'application/octet-stream' ).

  ls_payload-file_name    = gv_filename.
  ls_payload-mime_type    = lv_mime_type.
  ls_payload-file_size    = gv_filelen.
  ls_payload-file_content = lv_base64.
  ls_payload-upload_date  = sy-datum.
  ls_payload-upload_time  = sy-uzeit.

* JSON WE GOT
  lv_json = /ui2/cl_json=>serialize(
            data        = ls_payload
            compress    = abap_true
            pretty_name = /ui2/cl_json=>pretty_mode-camel_case ).


  CLEAR gs_indent_store.

  IF lv_mime_type IS NOT INITIAL.
    gs_indent_store-mime_type = lv_mime_type.
  ENDIF.
  IF lv_json IS NOT INITIAL.
    gs_indent_store-json_content  = lv_json.
  ENDIF.
  IF gv_operation <> 'C'  AND zps_well_indent-doc_id IS NOT INITIAL.
    gs_indent_store-doc_id      = zps_well_indent-doc_id.
  ELSE.
    gs_indent_store-doc_id      = cl_system_uuid=>create_uuid_x16_static( ).
    gv_current_doc =   gs_indent_store-doc_id .
    CLEAR zps_well_indent-doc_id.
    zps_well_indent-doc_id = gs_indent_store-doc_id.
  ENDIF.

  IF zps_well_indent-indent_no IS NOT INITIAL.
    gs_indent_store-indent_no = zps_well_indent-indent_no.
  ELSE.
    gs_indent_store-indent_no = gv_indent.
  ENDIF.
  gs_indent_store-geo_wellno  = zps_well_indent-geo_wellno.   "<-- tumhara "Well No." field, naam match kar lena
  gs_indent_store-file_name   = gv_filename.
  gs_indent_store-doc_content = gv_xstring.
  gs_indent_store-file_size   = gv_filelen.
  gs_indent_store-status      = 'P'.
  gs_indent_store-created_by  = sy-uname.
  GET TIME STAMP FIELD gs_indent_store-created_at.
  GSC_Uploaded  = abap_true.
  CLEAR ls_payload.
  CLEAR lv_json.


*  MESSAGE 'Document uploaded & stored successfully' TYPE 'S'.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form F_read_file
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM F_read_file .
  DATA: lv_xstring  TYPE xstring,
        lv_filename TYPE string,
        lv_fullpath TYPE string,
        lv_filesize TYPE i,
        lv_path     TYPE string,
        lv_action   TYPE i,
        lt_bin      TYPE STANDARD TABLE OF x255.

  IF GV_current_doc IS NOT INITIAL.
*-----------------------------------------------------------------------
* Read document from DB
*-----------------------------------------------------------------------
    SELECT SINGLE doc_content
                  file_name
                  file_size
    INTO (lv_xstring,
          lv_filename,
          lv_filesize)
    FROM zps_indent_store
    WHERE doc_id = gv_current_doc.

    IF sy-subrc <> 0.
      MESSAGE 'No document found' TYPE 'E'.
    ENDIF.


  ELSE.
    IF gv_operation <> 'C'.
*-----------------------------------------------------------------------
* Read document from DB
*-----------------------------------------------------------------------
      SELECT SINGLE doc_content
                    file_name
                    file_size
      INTO (lv_xstring,
            lv_filename,
            lv_filesize)
      FROM zps_indent_store
      WHERE GEO_wellNo = zps_well_indent-geo_wellno
        AND indent_no = zps_well_indent-indent_no.

      IF sy-subrc <> 0.
        MESSAGE 'No document found' TYPE 'E'.
      ENDIF.

    ENDIF.
  ENDIF.
*-----------------------------------------------------------------------
* Convert XSTRING # Binary table
*-----------------------------------------------------------------------
  CALL FUNCTION 'SCMS_XSTRING_TO_BINARY'
    EXPORTING
      buffer     = lv_xstring
    TABLES
      binary_tab = lt_bin
    EXCEPTIONS
      failed     = 1
      OTHERS     = 2.

  IF sy-subrc <> 0.
    MESSAGE 'Error converting document' TYPE 'E'.
  ENDIF.

*-----------------------------------------------------------------------
* Let user choose save location
*-----------------------------------------------------------------------
  cl_gui_frontend_services=>file_save_dialog(
    EXPORTING
      default_file_name = lv_filename
    CHANGING
      filename          = lv_filename
      path               = lv_path
      fullpath           = lv_fullpath
      user_action        = lv_action
    EXCEPTIONS
      OTHERS             = 1 ).

  IF lv_action <> cl_gui_frontend_services=>action_ok.
    MESSAGE 'Download cancelled' TYPE 'I'.
    RETURN.
  ENDIF.

*-----------------------------------------------------------------------
* Download file
*-----------------------------------------------------------------------
  cl_gui_frontend_services=>gui_download(
    EXPORTING
      filename     = lv_fullpath
      filetype     = 'BIN'
      bin_filesize = lv_filesize
    CHANGING
      data_tab     = lt_bin
    EXCEPTIONS
      file_write_error = 1
      no_batch         = 2
      gui_refuse_filetransfer = 3
      invalid_type     = 4
      OTHERS           = 5 ).

  IF sy-subrc <> 0.
    MESSAGE 'Error downloading file' TYPE 'E'.
  ENDIF.

*-----------------------------------------------------------------------
* Open file automatically
*-----------------------------------------------------------------------
  cl_gui_frontend_services=>execute(
    EXPORTING
      document = lv_fullpath
    EXCEPTIONS
      OTHERS   = 1 ).

  IF sy-subrc = 0.
    MESSAGE 'Document opened successfully' TYPE 'S'.
  ELSE.
    MESSAGE 'Document downloaded but could not be opened' TYPE 'W'.
  ENDIF.




ENDFORM.
*&---------------------------------------------------------------------*
*& Form lock_indent
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM lock_indent .
*  CHECK gv_locked IS INITIAL.
*  CALL FUNCTION 'ENQUEUE_EZGSC_INDENT'
*    EXPORTING
*      mode_zps_well_indent = 'E'
*      mandt                = sy-mandt
*      indent_no            = gsc_indent_no
*      geo_wellno           = zps_well_indent-geo_wellno
*      x_indent_no          = ' '
*      x_geo_wellno         = ' '
*      _scope               = '2'
*      _wait                = ' '
*      _collect             = ' '
*    EXCEPTIONS
*      foreign_lock         = 1
*      system_failure       = 2
*      OTHERS               = 3.
*  IF sy-subrc <> 0.
*
*    MESSAGE
*    'Indent already opened by another user' TYPE 'E'.
*
*  ENDIF.
*
*  gv_locked = 'X'.



ENDFORM.
*&---------------------------------------------------------------------*
*& Form Indent_deque
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM Indent_deque .
*  CHECK gv_locked = 'X'.
*  CALL FUNCTION 'DEQUEUE_EZGSC_INDENT'
*    EXPORTING
*      mode_zps_well_indent = 'E'
*      mandt                = sy-mandt
*      indent_no            = gsc_indent_no
*      geo_wellno           = zps_well_indent-geo_wellno
*      x_indent_no          = ' '
*      x_geo_wellno         = ' '
*      _scope               = '3'
*      _synchron            = ' '
*      _collect             = ' '.
*
*  CLEAR gv_locked.


ENDFORM.
*&---------------------------------------------------------------------*
*& Form F_send_mail_to_team
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM F_send_mail_to_team .
*  after completion of indent mail will be sent to team for information.
  PERFORM Fetch_user_details. "To whom will it be sent?


  DATA: lo_send_request  TYPE REF TO cl_bcs,
        lo_document      TYPE REF TO cl_document_bcs,
        lo_sender        TYPE REF TO cl_sapuser_bcs,
        lo_recipient     TYPE REF TO if_recipient_bcs,
        lt_recipients    TYPE bcsy_smtpa,
        lv_subject       TYPE so_obj_des,
        lt_body          TYPE bcsy_text,
        lv_result        TYPE os_boolean,
        lx_bcs_exception TYPE REF TO cx_bcs.

  TRY.
      "1. Create persistent send request
      lo_send_request = cl_bcs=>create_persistent( ).

      "2. Prepare mail body (each line = 255 char max)
      lv_subject = 'New Indent Creation Notification'.
      APPEND 'Dear Team,' TO lt_body.
      APPEND '' TO lt_body.
      APPEND |Indent no. { zps_well_indent-indent_no } and Well NO { zps_well_indent-geo_wellno } has been Created and forwarded for planning.| TO lt_body.

      "3. Create document
      lo_document = cl_document_bcs=>create_document(
                      i_type    = 'RAW'
                      i_text    = lt_body
                      i_subject = lv_subject ).

      lo_send_request->set_document( lo_document ).

      "4. TO recipient(s) - loop for multiple
*      lo_recipient = cl_cam_address_bcs=>create_internet_address( 'user1@company.com' ).
*      lo_send_request->add_recipient(
*            i_recipient = lo_recipient
*            i_express   = 'X' ).

      lo_recipient = cl_cam_address_bcs=>create_internet_address( '123418@ongc.co.in' ).
      lo_send_request->add_recipient(
            i_recipient = lo_recipient
            i_express   = 'X' ).
      "5. CC recipient
      lo_recipient = cl_cam_address_bcs=>create_internet_address( 'manager@company.com' ).
      lo_send_request->add_recipient(
            i_recipient = lo_recipient
            i_copy      = 'X' ).

*      "6. BCC recipient - this is the key parameter
*      lo_recipient = cl_cam_address_bcs=>create_internet_address( 'audit@company.com' ).
*      lo_send_request->add_recipient(
*            i_recipient  = lo_recipient
*            i_blind_copy = 'X' ).

      "7. Sender (optional, defaults to current user)
      lo_sender = cl_sapuser_bcs=>create( sy-uname ).
      lo_send_request->set_sender( lo_sender ).

      "8. Send immediately (not just queued in SOST)
      lo_send_request->set_send_immediately( 'X' ).
      lv_result = lo_send_request->send( i_with_error_screen = 'X' ).

      COMMIT WORK.

      IF lv_result = 'X'.
        MESSAGE 'Mail sent successfully' TYPE 'S'.
      ENDIF.

    CATCH cx_bcs INTO lx_bcs_exception.
      MESSAGE lx_bcs_exception->get_text( ) TYPE 'E'.
  ENDTRY.



ENDFORM.
*&---------------------------------------------------------------------*
*& Form Fetch_user_details
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM Fetch_user_details .

*DATA: gt_Name LIKE rgsb4 OCCURS 0 WITH HEADER LINE.


*-- Create a range to store the data from the Set
*RANGES: R_Bname FOR usr01-bname.
  DATA: lv_setid TYPE sethier-setid.

  CALL FUNCTION 'G_SET_GET_ID_FROM_NAME'
    EXPORTING
      shortname    = 'ZPSINDENT'
    IMPORTING
      new_setid    = lv_setid
    EXCEPTIONS
      no_set_found = 1
      OTHERS       = 2.

  IF sy-subrc <> 0.
    MESSAGE 'Set not found' TYPE 'E'.
  ENDIF.

  CALL FUNCTION 'G_SET_GET_ALL_VALUES'
    EXPORTING
      setnr         = lv_setid
    TABLES
      set_values    = gt_name
    EXCEPTIONS
      set_not_found = 1
      OTHERS        = 2.

  IF sy-subrc <> 0.
    MESSAGE 'Unable to read set values' TYPE 'E'.
  ENDIF.
*-- Read the set
*  CALL FUNCTION 'G_SET_GET_ALL_VALUES'
*    EXPORTING
*      setnr         = 'zpsindent'
*    TABLES
*      set_values    = gt_Name
*    EXCEPTIONS
*      set_not_found = 1
*      OTHERS        = 2.
*
*  IF sy-subrc <> 0.
*    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
*    WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
*  ENDIF.

*-- populate the range
  CLEAR R_Bname[].
  R_Bname-sign = 'I'.
  R_Bname-option = 'EQ'.

  LOOP AT gt_name.
    R_Bname-low = gt_name-from.
    APPEND R_Bname.
  ENDLOOP.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form F_workflow_trigger
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM F_workflow_trigger .
  DATA(lo_wf) = NEW zcl_well_indent_wf( iv_indent_no = zps_well_indent-indent_no ).
  lo_wf->raise_created(
  EXPORTING
    im_indent_no = zps_well_indent-indent_no
   ).
ENDFORM.
*&---------------------------------------------------------------------*
*& Form CLear_workarea_table
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM CLear_workarea_table .
  CLEAR:
      zps_well_indent,
      zps_well_indent-geo_wellno,
      gsc_indent_no,
      gv_indent,
      gsc_indent_no,
      gv_p_inc_date,
      gv_p_drill_date,
      gv_number_generated,
      gsc_approver.
  CLEAR:
      gv_well_comple_num,
      gsc_woj_objective,
      gsc_primary_job,
      gsc_secondary_job,
      gsc_tertiary_job,
      gsc_tent_job_plan,
      gsc_production_mode,
      gsc_production_mode_post,
      gsc_production_status,
      gsc_pre_woj_obj,
      gsc_curr_res_layer,
      gsc_post_res_layer,
      gsc_indent_no,
      gsc_well_type,
      gsc_geo_wellno,
      GSC_Uploaded,
      gsc_approver,
      zps_well_indent.
*      gt_domvalues,
*      gt_offshore,
*      gt_woj_priority,
*      gt_comletion_dtl,
*      gt_completion_type,
*      gt_domvalues_mth,
*      gt_onland,
*      gt_woj_priority,

*      GV_dropdown_req,
*      gv_current_doc,

ENDFORM.
