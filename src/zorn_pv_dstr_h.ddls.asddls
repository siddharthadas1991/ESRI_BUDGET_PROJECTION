@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View - Distribution Header'
@Metadata.allowExtensions: true
define root view entity ZORN_PV_DSTR_H
  provider contract transactional_query
  as projection on ZORN_RV_DSTR_H
{
  key SapUUID,
      FiscalYr,
      DistType,
      SetRelease,  
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      LocalLastChangedAt,

      /* Associations */
      _Detail1 : redirected to composition child ZORN_PV_DSTR_D1,
      _Detail2 : redirected to composition child ZORN_PV_DSTR_D2,
      _Detail3 : redirected to composition child ZORN_PV_DSTR_D3
}
