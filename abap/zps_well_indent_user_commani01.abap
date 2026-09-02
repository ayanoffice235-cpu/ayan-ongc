*----------------------------------------------------------------------*
***INCLUDE ZPS_WELL_INDENT_USER_COMMANI01.
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_9000  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE user_command_9000 INPUT.

  CLEAR ok_code.
  ok_code = sy-ucomm.


  CASE  ok_code.


    WHEN 'BACK' OR 'EXIT'.
      PERFORM Indent_deque.
       PERFORM CLear_workarea_table.
      LEAVE TO SCREEN 0.

    WHEN 'SAVE'.
      " Pehle desc # code convert karo
      PERFORM fill_approver.
      PERFORM F_approver_auth.
      IF gv_operation = 'C'.
        PERFORM convert_desc_to_code.
        PERFORM Insert_data.
      ELSEIF gv_operation = 'U'.
        PERFORM convert_desc_to_code.
        PERFORM Fill_approver.
        PERFORM FIll_ALL_DATA.
        PERFORM save_well_indent.
        PERFORM Indent_deque.
      ENDIF.



    WHEN 'DELETE'.
      IF gv_operation = 'D'.
        PERFORM Delete_indent_record.
      ENDIF.
  ENDCASE.


ENDMODULE.
MODULE fetch_well_header INPUT.



  IF zps_well_indent-geo_wellno IS NOT INITIAL.



    IF gv_pre_well_no <> zps_well_indent-geo_wellno.
      gs_zps_well_indent-geo_wellno = zps_well_indent-geo_wellno.
      gv_flag = abap_true.  "pass abap true means we have to fetch data
* Fetch well header data
      SELECT SINGLE
        wellid ,
        bukrs ,
        location,
        project,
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
        INTO @DATA(ls_well_header).

      IF sy-subrc <> 0.
        MESSAGE e000(zps_indent).
      ELSE.

*        GV_bukrs = ls_well_header-bukrs.   " change logic


        IF ls_well_header-location <> 'O'.
          ls_well_header-water_dep = 0.
        ENDIF.
** fetch all fiels
*        SELECT well_field FROM zps_woregion
*          WHERE project = @ls_well_header-project  "as asset
*          INTO TABLE @GT_Fields.
**if no found show information
*        IF sy-subrc <> 0.
*          MESSAGE : i001(zps_indent).
*        ENDIF.
*
*        LOOP AT GT_fielDs INTO Gs_fields.
*          ls_value-key  = Gs_fields-well_field.
*          ls_value-text = Gs_fields-well_field.
*          APPEND ls_value TO lt_values.
*        ENDLOOP.
*        CALL FUNCTION 'VRM_SET_VALUES'
*          EXPORTING
*            id     = 'ZPS_WELL_INDENT-Well_FIELD'
*            values = lt_values.
*     proces aheadr.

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
*        zps_well_indent-asset  = ls_well_header-project.
        zps_well_indent-platform = ls_well_header-platform.
        ZPS_well_indent-well_field = ls_well_header-well_field.
        zps_well_indent-water_dep = ls_well_header-water_dep.
        zps_well_indent-water_dep = ls_well_header-water_dep.


*        GS_zps_well_indent-wellid = ls_well_header-wellid.
*        GS_zps_well_indent-asset  = ls_well_header-project.
*        GS_zps_well_indent-platform = ls_well_header-platform.
*        GS_ZPS_well_indent-well_field = ls_well_header-well_field.
*        GS_zps_well_indent-water_dep = ls_well_header-water_dep.
*
*        GS_zps_well_indent-water_dep = ls_well_header-water_dep.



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
            gv_bukrs = ls_geowellh-bukrs.
*          zps_well_indent-asset = ls_geowellh-project.
          ENDIF.
        ENDIF.





      ENDIF.



      gv_pre_well_no = zps_well_indent-geo_wellno.
    ELSE.
      gv_flag = abap_false.
    ENDIF.


  ENDIF.




ENDMODULE.
*&---------------------------------------------------------------------*
*& Module FETCH_COMPLETION_DETAILS INPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE fetch_completion_details INPUT.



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


ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  FETCH_PRODUCTION_STATUS  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE fetch_production_status INPUT.
*  fetching Production status Data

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

      gv_well_comple_num = ls_prod_wcvd-wc_no.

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

        REFRESH gt_domvalues.
        CLEAR gs_domvalue.

        CALL FUNCTION 'DD_DOMVALUES_GET'
          EXPORTING
            domname        = 'OIU_PRD_MTH_CD' "OIU_WC_STATUS_CD
            text           = 'X'
            langu          = sy-langu
          TABLES
            dd07v_tab      = Gt_domvalues
          EXCEPTIONS
            wrong_textflag = 1
            OTHERS         = 2.

        IF sy-subrc = 0.

          READ TABLE gt_domvalues INTO gs_domvalue
            WITH KEY domvalue_l = ls_prod_wcvd-status_cd.
          IF sy-subrc = 0.

            IF sy-subrc = 0.
              gsc_production_status = gs_domvalue-ddtext.

            ENDIF. "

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



ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  FETCH_RESERVOIR_INFORMATION  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE fetch_reservoir_information INPUT.
  IF gv_flag = abap_true.

    IF gv_well_comple_num IS NOT INITIAL.

*      SELECT SINGLE
*            wl_no ,
*            wc_no ,
*            docnr ,
*            docyr
*      FROM oiu_pr_wc
*      WHERE wL_no = @zps_well_indent-wellid AND wC_NO = @gv_well_comple_num
*      INTO @DATA(LS_pr_wc).
*
*      IF sy-subrc = 0.
*        SELECT SINGLE docnr,
*                      docyr
*          FROM oiu_me_medoc
*            INTO @DATA(ls_medoc)
*          WHERE src_docnr = @LS_pr_wc-docnr AND src_docyr = @ls_pr_wc-docyr.
*
*        IF sy-subrc = 0.
*          IF ls_medoc-docnr IS NOT INITIAL OR ls_medoc-docnr IS NOT INITIAL.
*
*            SELECT  SINGLE merdg
*              FROM oiu_me_medoc_it
*              WHERE docnr = @ls_medoc-docnr AND docyr = @ls_medoc-docyr  AND rdgid = 'Z1'
*              INTO @DATA(lv_merDG).
*            IF sy-subrc = 0.
*              zps_well_indent-curr_res_layer = lv_merDG.
*            ENDIF.
*
*          ENDIF.
*        ENDIF.
*
*      ENDIF.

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


ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  FETCH_WORKOVER_SUMMARY  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE fetch_workover_summary INPUT.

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
**    SELECT mstcode
**            code_desc
**      FROM zpswomst
**      INTO TABLE gt_objective
**      WHERE mstgrp = 'WOJOB'.
**
**    DATA lv_text TYPE char35.
**
**
**    IF sy-subrc = 0.
**      REFRESH lt_values.
**      CLEAR ls_value.
**      LOOP AT gt_objective INTO gs_objective.
**
**        CLEAR: ls_value, lv_text.
***
**        lv_text = gs_objective-code_desc.
**
**
**        IF lv_text CP 'WO -*'.
**          REPLACE FIRST OCCURRENCE OF 'WO - ' IN lv_text WITH ''.
**          CONDENSE lv_text.
**        ENDIF.
**
**        ls_value-key  = gs_objective-mstcode.
**        ls_value-text = lv_text.
**
**        APPEND ls_value TO lt_values.
**
**      ENDLOOP.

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






**      lt_fields = VALUE #(
**        ( 'GSC_WOJ_OBJECTIVE' )
**        ( 'GSC_PRIMARY_JOB' )
**        ( 'GSC_SECONDARY_JOB' )
**        ( 'GSC_TERTIARY_JOB' )
**        ( 'GSC_TENT_JOB_PLAN' )
**        ( 'GSC_PRE_WOJ_OBJ' )
**      ).
**      LOOP AT lt_fields INTO lv_field.
**
**        CALL FUNCTION 'VRM_SET_VALUES'
**          EXPORTING
**            id     = lv_field
**            values = lt_values.
**
**      ENDLOOP.
**    ENDIF.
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





ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  FETCH_DETAIL_ACTION_PLAN  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE fetch_detail_action_plan INPUT.
*  IF gv_flag = abap_true.   " start
*
****  Create dropdown for WOJ priority
***    REFRESH lt_WOJ_PRIORITY.
***    CLEAR ls_value.
***    ls_value-key  = 'Very High'.
***    ls_value-text = 'Very High'.
***    APPEND ls_value TO lt_WOJ_PRIORITY.
***
***    CLEAR ls_value.
***    ls_value-key  = 'High'.
***    ls_value-text = 'High'.
***    APPEND ls_value TO lt_WOJ_PRIORITY.
***
***    CLEAR ls_value.
***    ls_value-key  = 'Medium'.
***    ls_value-text = 'Medium'.
***    APPEND ls_value TO lt_WOJ_PRIORITY.
***
***    CLEAR ls_value.
***    ls_value-key  = 'Low'.
***    ls_value-text = 'Low'.
***    APPEND ls_value TO lt_WOJ_PRIORITY.
***
***    CALL FUNCTION 'VRM_SET_VALUES'
***      EXPORTING
***        id     = 'ZPS_WELL_INDENT-WOJ_PRIORITY'
***        values = lt_WOJ_PRIORITY.
***
***    CLEAR ls_value.

*  ENDIF.                     "End

ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0110  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE user_command_0110 INPUT.
*if zps_well_indent-curr_res_layer is NOT INITIAL.
  DATA: lv_current_res_layer    TYPE c LENGTH 20,
        lv_post_job_res_layer   TYPE c LENGTH 20,

        lv_current_res_pressure TYPE p LENGTH 7 DECIMALS 2,
        lv_current_tvd          TYPE p LENGTH 7 DECIMALS 2,
        lv_target_res_pressure  TYPE p LENGTH 7 DECIMALS 2,
        lv_target_layer_tvd     TYPE p LENGTH 7 DECIMALS 2,

        lv_same_layer_spgr      TYPE p LENGTH 3 DECIMALS 2,
        lv_change_layer_spgr    TYPE p LENGTH 3 DECIMALS 2,

        lv_overburden_same      TYPE p LENGTH 3 DECIMALS 2,
        lv_overburden_change    TYPE p LENGTH 3 DECIMALS 2,

        lv_conversion_factor    TYPE p LENGTH 6 DECIMALS 4,
        lv_multiplier           TYPE p LENGTH 3 DECIMALS 0,

        lv_pressure_value       TYPE p LENGTH 9 DECIMALS 2,
        lv_pressure_kgcm2       TYPE p LENGTH 9 DECIMALS 2.

  lv_current_res_layer    = gsc_curr_res_layer.
  lv_post_job_res_layer   = gsc_post_res_layer.

  lv_current_res_pressure = zps_well_indent-pres_res_pres.
  lv_current_tvd          = zps_well_indent-tvd_pres_ref.

  lv_target_res_pressure  = zps_well_indent-targ_res_pres.
  lv_target_layer_tvd     = zps_well_indent-tvd_targ_ref.

  lv_overburden_same      = '200'.
  lv_overburden_change    = '300'.

  lv_conversion_factor    = '14.2233'.
  lv_multiplier           = '10'.

  IF lv_target_layer_tvd IS INITIAL .
    lv_target_layer_tvd = lv_current_tvd.
  ENDIF.

*  IF zps_well_indent-curr_res_layer  = zps_well_indent-post_res_layer.

  IF lv_conversion_factor IS NOT INITIAL
      AND lv_current_tvd IS NOT INITIAL
    AND    lv_conversion_factor IS NOT INITIAL
     AND lv_target_layer_tvd IS NOT INITIAL..
    lv_pressure_value = lv_current_res_pressure
                        + lv_overburden_same.

    lv_pressure_kgcm2 = lv_pressure_value
                        / lv_conversion_factor.

    lv_same_layer_spgr = ( lv_pressure_kgcm2
                           / lv_current_tvd )
                         * lv_multiplier.

    zps_well_indent-ant_brine_mwt = lv_same_layer_spgr.




*  ELSE.

    lv_pressure_value = lv_target_res_pressure
                  + lv_overburden_change.

    lv_pressure_kgcm2 = lv_pressure_value
                        / lv_conversion_factor.

    lv_change_layer_spgr = ( lv_pressure_kgcm2
                             / lv_target_layer_tvd )
                           * lv_multiplier.

    zps_well_indent-ant_brine_mwt_p = lv_change_layer_spgr.

  ENDIF.
*  ENDIF.
*endif.

  IF GV_operation <> 'C'.
    gv_bukrs = zps_well_indent-bukrs.
  ENDIF.

  IF zps_well_indent-cluster_well IS NOT INITIAL.

    DATA(lv_cluster_valid) = abap_false.

    "  Try zps_geowellh first (primary source)
    SELECT SINGLE wellid
      FROM zps_geowellh
      WHERE bukrs  = @gv_bukrs
        AND wellid = @zps_well_indent-cluster_well
      INTO @DATA(lv_dummy).

    IF sy-subrc = 0.
      lv_cluster_valid = abap_true.
    ELSE.
      "  Fallback: try geo_wellno in zps_geowellh
      SELECT SINGLE geo_wellno
        FROM zps_geowellh
        WHERE bukrs      = @gv_bukrs
          AND geo_wellno = @zps_well_indent-cluster_well
        INTO @DATA(lv_dummy2).

      IF sy-subrc = 0.
        lv_cluster_valid = abap_true.
      ELSE.
        "  Last resort: check zps_wellmast
        SELECT SINGLE geo_wellno
          FROM zps_wellmast
          WHERE bukrs      = @gv_bukrs
            AND geo_wellno = @zps_well_indent-cluster_well
          INTO @DATA(lv_dummy3).

        IF sy-subrc = 0.
          lv_cluster_valid = abap_true.
        ENDIF.
      ENDIF.
    ENDIF.

    IF lv_cluster_valid = abap_false.

      MESSAGE e003(zps_indent)
              WITH zps_well_indent-cluster_well gv_bukrs
              DISPLAY LIKE 'I'.
    ENDIF.

  ENDIF.



  "  Validate Current Perforation Interval Count (max 10)
  IF zps_well_indent-curr_perf_cnt IS NOT INITIAL
  AND zps_well_indent-curr_perf_cnt > 10.
    MESSAGE 'Current No of Intervals should be less than or equal to 10'
      TYPE 'E' DISPLAY LIKE 'I'.
  ENDIF.

  "  Validate Post Perforation Interval Count (max 10)
  IF zps_well_indent-post_perf_cnt IS NOT INITIAL
  AND zps_well_indent-post_perf_cnt > 10.
    MESSAGE 'Post No of Intervals should be less than or equal to 10'
      TYPE 'E' DISPLAY LIKE 'I'.
  ENDIF.

  CLEAR:
  lv_current_res_pressure,
  lv_current_tvd,
  lv_target_res_pressure,
  lv_target_layer_tvd,

  lv_same_layer_spgr,
  lv_change_layer_spgr,

  lv_overburden_same,
  lv_overburden_change,

  lv_conversion_factor,
  lv_multiplier,

  lv_pressure_value,
  lv_pressure_kgcm2.


*  Upload functionality Implemented.
  ok_code = sy-ucomm.
  CLEAR sy-ucomm.

  CASE ok_code.
    WHEN 'UPLOAD'.
      PERFORM f_browse_and_upload.
    WHEN 'READ'.
      "... existing logic
      PERFORM F_read_file.
  ENDCASE.




ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  FILL_ALL_DATA  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE fill_all_data INPUT.

  zps_well_indent-woj_objective =  gsc_woj_objective.
  zps_well_indent-primary_job =  gsc_primary_job.
  zps_well_indent-secondary_job =  GSC_Secondary_Job.
  zps_well_indent-tertiary_job =  GSC_Tertiary_Job.
  zps_well_indent-tent_job_plan =  gsc_tent_job_plan.
*  zps_well_indent-curr_prod_mode =  gsc_production_mode.
  zps_well_indent-pres_prod_stat =  GSC_PRODuction_status.
  zps_well_indent-prev_wo_obj =  gsc_pre_woj_obj.
*  zps_well_indent-curr_res_layer =  gsc_curr_res_layer.


ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  CREATE_DROPDOWN  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE create_dropdown INPUT.
  IF GV_dropdown_req <> abap_true.
    PERFORM f_DROPDOWN_FOR_JOB.
    GV_dropdown_req = abap_true.
  ENDIF.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  FETCH_SAVED_DATA  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE fetch_saved_data INPUT.
  PERFORM Fetch_indent_data.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  FETCH_DATA  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE fetch_data INPUT.


  IF gv_operation = 'C'.
    "  New record: fetch master/reference data from source tables
    PERFORM Fetch_well_header.
    PERFORM Fetch_Completion_Details.
    PERFORM Fetch_production_status.
    PERFORM Fetch_resorviour_information.
    PERFORM Fetch_workover_summary.
    PERFORM FIll_ALL_DATA.

  ELSEIF  gv_operation = 'D' OR  gv_operation = 'R' OR gv_operation = 'U'.
    "  Existing record: load previously saved indent data

    PERFORM Fetch_indent_data.
    IF gv_operation = 'U'.
      PERFORM lock_indent.
    ENDIF.
  ENDIF.

ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  CHECK_EXIT_COMMANDS  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE check_exit_commands INPUT.
  CASE sy-ucomm.
    WHEN 'BACK' OR 'EXIT'.
      " seedha yahan handle karo
      PERFORM Indent_deque.
      LEAVE TO SCREEN 0.  " ya apna logic
  ENDCASE.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  CHECK_EXIT_COMMAND  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE check_exit_command INPUT.

  IF sy-ucomm = 'BACK' OR sy-ucomm =  'EXIT' OR sy-ucomm = 'CANCLE'.
     PERFORM CLear_workarea_table.
    LEAVE TO SCREEN 0.
  ENDIF.

ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  VALIDATION  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE validation INPUT.
  IF sy-ucomm = 'SAVE' AND ZPS_WEll_indent-geo_wellno IS NOT  INITIAL.


    IF zps_well_indent-tvd_pres_ref IS INITIAL.
      MESSAGE : 'Please Enter TVD Pressure' TYPE 'E'.
    ENDIF.

*  ENDIF.
  ENDIF.


ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  VALIDATION_TAB2  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE validation_tab2 INPUT.
  IF ZPS_WEll_indent-geo_wellno IS NOT  INITIAL.
    if gv_operation = 'C'.
    IF gsc_curr_res_layer IS INITIAL.
      MESSAGE 'Current Reservoir Layer is mandatory' TYPE 'E'.
    ENDIF.
    endif.

    IF zps_well_indent-curr_perf_cnt IS INITIAL.
      MESSAGE 'Current Perf Count is mandatory' TYPE 'E'.
    ENDIF.

    IF zps_well_indent-pres_res_pres IS INITIAL.
      MESSAGE 'Present Reservoir Pressure is mandatory' TYPE 'E'.
    ENDIF.

    IF zps_well_indent-targ_res_pres IS INITIAL.
      MESSAGE 'Target Reservoir Pressure is mandatory' TYPE 'E'.
    ENDIF.

    IF zps_well_indent-pres_res_temp IS INITIAL.
      MESSAGE 'Present Reservoir Temperature is mandatory' TYPE 'E'.
    ENDIF.

    IF zps_well_indent-tvd_pres_ref IS INITIAL.
      MESSAGE 'TVD Present Reference is mandatory' TYPE 'E'.
    ENDIF.

FIELD-SYMBOLS:
  <lv_from> TYPE any,
  <lv_to>   TYPE any.

DATA:
  lv_fields TYPE string,
  lv_index TYPE i.
*---------------------------------------------------------------------*
* Present Perforation Validation
*---------------------------------------------------------------------*
DO zps_well_indent-curr_perf_cnt TIMES.

  lv_index = sy-index.

  ASSIGN COMPONENT |PERF_FROM_{ lv_index }|
         OF STRUCTURE zps_well_indent TO <lv_from>.

  IF <lv_from> IS ASSIGNED
     AND <lv_from> IS NOT INITIAL.

    IF <lv_from> <= 99.
      MESSAGE |PERF_FROM_{ lv_index } must be greater than 99| TYPE 'E'.
    ENDIF.

  ENDIF.

  ASSIGN COMPONENT |PERF_TO_{ lv_index }|
         OF STRUCTURE zps_well_indent TO <lv_to>.

  IF <lv_to> IS ASSIGNED
     AND <lv_to> IS NOT INITIAL.

    IF <lv_to> <= 99.
      MESSAGE |PERF_TO_{ lv_index } must be greater than 99| TYPE 'E'.
    ENDIF.

  ENDIF.

ENDDO.
*---------------------------------------------------------------------*
* Post Perforation Validation
*---------------------------------------------------------------------*
DO zps_well_indent-post_perf_cnt TIMES.

  lv_index = sy-index.

  ASSIGN COMPONENT |PPERF_FROM_{ lv_index }|
         OF STRUCTURE zps_well_indent TO <lv_from>.

  IF <lv_from> IS ASSIGNED
     AND <lv_from> IS NOT INITIAL.

    IF <lv_from> <= 99.
      MESSAGE |PPERF_FROM_{ lv_index } must be greater than 99| TYPE 'E'.
    ENDIF.

  ENDIF.

  ASSIGN COMPONENT |PPERF_TO_{ lv_index }|
         OF STRUCTURE zps_well_indent TO <lv_to>.

  IF <lv_to> IS ASSIGNED
     AND <lv_to> IS NOT INITIAL.

    IF <lv_to> <= 99.
      MESSAGE |PPERF_TO_{ lv_index } must be greater than 99| TYPE 'E'.
    ENDIF.

  ENDIF.

ENDDO.

*  IF zps_well_indent-tvd_targ_ref IS INITIAL.
*    MESSAGE 'TVD Target Reference is mandatory' TYPE 'E'.
*  ENDIF.

*  IF gsc_post_res_layer IS INITIAL.
*    MESSAGE 'Post Reservoir Layer is mandatory' TYPE 'E'.
*  ENDIF.

*  IF zps_well_indent-post_perf_cnt IS INITIAL.
*    MESSAGE 'Post Perf Count is mandatory' TYPE 'E'.
*  ENDIF.






  ENDIF.

ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  VALIDATION_TAB3  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE validation_tab3 INPUT.
  IF ZPS_WEll_indent-geo_wellno IS NOT  INITIAL.
    IF zps_well_indent-compl_type IS INITIAL.
      MESSAGE 'Completion Type is mandatory' TYPE 'E'.
    ENDIF.

    IF zps_well_indent-compl_detail IS INITIAL.
      MESSAGE 'Completion details is mandatory' TYPE 'E'.
    ENDIF.
  ENDIF.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  VALIDATION_TAB4  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE validation_tab4 INPUT.
  IF ZPS_WEll_indent-geo_wellno IS NOT  INITIAL.
    IF zps_well_indent-exp_gas_rate IS INITIAL.
      MESSAGE 'EXP_GAS_RATE is mandatory' TYPE 'E'.
    ENDIF.

    IF zps_well_indent-exp_oil_rate IS INITIAL.
      MESSAGE 'EXP_OIL_RATE is mandatory' TYPE 'E'.
    ENDIF.
  ENDIF.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  VALIDATION_TAB5  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE validation_tab5 INPUT.
  IF ZPS_WEll_indent-geo_wellno IS NOT  INITIAL.
    IF gsc_woj_objective IS INITIAL.
      MESSAGE 'GSC_WOJ_OBJECTIVE is mandatory' TYPE 'E'.
    ENDIF.


    IF gsc_pre_woj_obj IS INITIAL.
      MESSAGE 'GSC_PRE_WOJ_OBJ is mandatory' TYPE 'E'.
    ENDIF.
  ENDIF.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  VALIDATION_TAB6  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE validation_tab6 INPUT.
  IF zps_well_indent-geo_wellno IS NOT INITIAL.
    IF gsc_primary_job IS INITIAL.
      MESSAGE 'GSC_PRIMARY_JOB is mandatory' TYPE 'E'.
    ENDIF.
  ENDIF.
ENDMODULE.
