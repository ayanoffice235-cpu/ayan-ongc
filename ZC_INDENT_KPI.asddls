@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Indent pipeline KPI - count by company code and stage'
define view entity ZC_INDENT_KPI
  as select from ZI_INDENT_PIPELINE
{
  key CompanyCode,
  key Stage,
      count(*) as Indents
}
group by
  CompanyCode,
  Stage
