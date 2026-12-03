@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View - AGM1'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZORN_RV_AGM1
  as select from zorn_dt_agm1
  association to parent ZORN_RV_AGM as _Header on $projection.h_sap_uuid = _Header.SapUUID
{
  key    item_uuid             as item_uuid,
  key    h_sap_uuid            as h_sap_uuid,
         line_no               as Line_No,
         acct_group_l1         as acct_group_l1,
         acct_group_l2         as acct_group_l2,
         acct_group_l3         as acct_group_l3,
         gl_account            as gl_account,
         gl_description        as gl_description,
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
