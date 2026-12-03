@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View - Distribution Detail 1'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZORN_RV_DSTR_D1
  as select from zorn_dt_dstr_d1
  association to parent ZORN_RV_DSTR_H as _Header
    on $projection.h_sap_uuid = _Header.SapUUID
{
  key item_uuid,
  key h_sap_uuid,
      acct_group            as AcctGroup,
      src_of_cost           as SrcOfCost,
      entity                as EntityName,
      ratio_perc            as ratio_perc,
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

      /* Associations */
      _Header
}
