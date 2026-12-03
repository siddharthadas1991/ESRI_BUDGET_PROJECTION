@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View - Budget Header'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZORN_PV_BUDGET_H
  provider contract transactional_query
  as projection on ZORN_RV_BUDGET_H

{
  key SapUUID,
      BudgProj,
      FiscalYr,
      BudgetVer,
      SetDeflt,
      set_release,
      markup_perc,
      base_budget_ver,
      FiscalYrTot,
      base_budget_sapid,
      base_budget_fyr,
      Q1Tot,
      Q2Tot,
      Q3Tot,
      Q4Tot,
      @Semantics: {
        user.createdBy: true
      }
      CreatedBy,
      @Semantics: {
        systemDateTime.createdAt: true
      }
      CreatedAt,
      @Semantics: {
        user.lastChangedBy: true
      }
      LastChangedBy,
      @Semantics: {
        systemDateTime.lastChangedAt: true
      }
      LastChangedAt,
      @Semantics: {
        systemDateTime.localInstanceLastChangedAt: true
      }
      LocalLastChangedAt,
      /* Associations */
      _details : redirected to composition child ZORN_PV_BUDGET_D
}
