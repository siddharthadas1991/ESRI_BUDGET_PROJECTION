@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View - Distribution Detail 2'
@Metadata.allowExtensions: true
define view entity ZORN_PV_DSTR_D2
  as projection on ZORN_RV_DSTR_D2
{
  key item_uuid,
  key h_sap_uuid,
      AcctGroup,
      SrcOfCost,
      Division,
      ratio_perc,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      LocalLastChangedAt,

      /* Associations */
      _Header : redirected to parent ZORN_PV_DSTR_H
}
