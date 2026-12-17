@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED   -- TEST ONLY: switch to #CHECK + DCL on BUKRS before go-live
@EndUserText.label: 'Indent pipeline - one row per indent'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_INDENT_PIPELINE
  as select from zps_well_indent as wi
    left outer join zpscivilindent as ci
      on  ci.indent_no = wi.indent_no
      and ci.deletion  <> 'X'
    left outer join zps_woj_plan as wp
      on  wp.indent_no = wi.indent_no
      and wp.deletion  <> 'X'
{
  key wi.indent_no                                   as IndentNo,
      wi.geo_wellno                                  as WellNo,
      wi.wellid                                      as WellId,
      wi.bukrs                                       as CompanyCode,
      wi.asset                                       as Asset,
      wi.cdate                                       as IndentCreatedOn,
      wi.approve_date                                as IndentApprovedOn,

      -- ---------- Well indent status (ASSUMED codes - verify domain ZAPSTATUS in SE11)
      case wi.zapprove
        when 'A' then 'APPROVED'
        when 'R' then 'REJECTED'
        when ' ' then 'DRAFT'
        else 'PENDING'
      end                                            as WellIndentStatus,

      -- ---------- Civil indent status (stored as 'D' = draft, 'S' = submit by the module pool)
      case
        when ci.indent_no is null then 'NOT_CREATED'
        when ci.zapprove = 'S'    then 'SUBMITTED'
        else 'DRAFT'
      end                                            as CivilIndentStatus,

      -- ---------- MDT final-submit count (0..7) = the 7 role buttons of screen 9004
      cast(
        case when ci.civil_rep_date  <> '00000000' then 1 else 0 end +
        case when ci.cm_rep_date     <> '00000000' then 1 else 0 end +
        case when ci.log_rep_date    <> '00000000' then 1 else 0 end +
        case when ci.laq_rep_date    <> '00000000' then 1 else 0 end +
        case when ci.ggs_im_rep_date <> '00000000' then 1 else 0 end +
        case when ci.elec_rep_date   <> '00000000' then 1 else 0 end +
        case when ci.sst_rep_date    <> '00000000' then 1 else 0 end
        as abap.int4)                                as MdtDone,

      case when ci.oper_mgr_date <> '00000000' then 'X' else ' ' end as OperMgrSigned,

      -- ---------- WOJ plan status (ASSUMED rule - verify with business)
      case
        when wp.indent_no is null         then 'NOT_STARTED'
        when wp.job_detail_summ <> ' '     then 'COMPLETED'
        when wp.zapprove = 'A'            then 'APPROVED'
        else 'IN_PLAN'
      end                                            as WojPlanStatus,

      wp.job_no                                      as JobNo,
      wp.deploy_no                                   as DeployNo,
      wp.job_plan_date                               as JobPlanDate,
      wp.delay_days                                  as DelayDays,

      -- ---------- Current stage (same logic as the HTML demo)
      case
        when wp.indent_no is not null and wp.job_detail_summ <> ' ' then 'COMPLETED'
        when wp.indent_no is not null                              then 'WOJ_PLAN'
        when wi.zapprove = 'R'                                     then 'WELL_INDENT'
        when wi.zapprove = 'A' and ci.indent_no is null            then 'CIVIL_INDENT'
        when wi.zapprove = 'A' and ci.zapprove <> 'S'              then 'CIVIL_INDENT'
        when wi.zapprove = 'A'                                     then 'MDT_SIGNOFF'
        else 'WELL_INDENT'
      end                                            as Stage,

      -- ---------- Aging in days since indent creation
      dats_days_between( wi.cdate, $session.system_date ) as AgeDays
}
where wi.deletion <> 'X'
