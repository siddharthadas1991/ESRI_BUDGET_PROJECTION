@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View - Budget Details'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZORN_RV_BUDGET_D
  as select from zorn_dt_budget_d as _details
  association to parent ZORN_RV_BUDGET_H as _Header on $projection.h_sap_uuid = _Header.SapUUID
{
  key    item_uuid             as item_uuid,
  key    h_sap_uuid            as h_sap_uuid,
         line_no               as Line_No, 
         _details.acct_group   as AcctGroup,
         _details.parent_div   as ParentDiv,
         _details.vertical     as Vertical,
         _details.q1           as Q1,
         _details.q2           as Q2,
         _details.q3           as Q3,
         _details.q4           as Q4,
         _details.f_yr_tot     as FYrTot,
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
         _Header
}
