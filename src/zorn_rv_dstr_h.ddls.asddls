@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View - Distribution Header'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZORN_RV_DSTR_H
  as select from zorn_dt_dstr_h
  composition [0..*] of ZORN_RV_DSTR_D1 as _Detail1
  composition [0..*] of ZORN_RV_DSTR_D2 as _Detail2
  composition [0..*] of ZORN_RV_DSTR_D3 as _Detail3
{
  key sap_uuid              as SapUUID,
      fiscal_yr             as FiscalYr,
      dist_type             as DistType,
      set_release           as SetRelease,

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
      _Detail1,
      _Detail2,
      _Detail3
}
