@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View - Distribution Detail 3'
@Metadata.allowExtensions: true
define view entity ZORN_PV_DSTR_D3
  as projection on ZORN_RV_DSTR_D3
{
  key item_uuid,
  key h_sap_uuid,
      AcctGroup,
      Division,
      Vertical,
      ratio_perc,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      LocalLastChangedAt,

      /* Associations */
      _Header : redirected to parent ZORN_PV_DSTR_H
}
