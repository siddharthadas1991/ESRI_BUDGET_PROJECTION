@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View - Budget Header'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZORN_RV_BUDGET_H
  as select from zorn_dt_budget_h as _Header
  composition [0..*] of ZORN_RV_BUDGET_D as _details
{
  key sap_uuid              as SapUUID,
      _Header.budg_proj     as BudgProj,
      _Header.fiscal_yr     as FiscalYr,
      _Header.budget_ver    as BudgetVer,
      _Header.set_deflt     as SetDeflt,
      _Header.set_release     as set_release,
      _Header.markup_perc as markup_perc,
      _Header.base_budget_ver as  base_budget_ver, 
      _Header.fiscal_yr_tot as FiscalYrTot,
      _Header.base_budget_sapid as base_budget_sapid,
      _Header.base_budget_fyr as base_budget_fyr,
      
      
      _Header.q1_tot        as Q1Tot,
      _Header.q2_tot        as Q2Tot,
      _Header.q3_tot        as Q3Tot,
      _Header.q4_tot        as Q4Tot,
      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,
      @Semantics.user.lastChangedBy: true
      last_changed_by       as LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      _details
}
