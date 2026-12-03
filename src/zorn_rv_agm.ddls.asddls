@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true 
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZORN_RV_AGM
  as select from zorn_dt_agm as _Header
  composition [0..*] of ZORN_RV_AGM1 as _details
{
  key sap_uuid as SapUUID,
  company_code as CompanyCode,
  @Semantics.user.createdBy: true
  created_by as CreatedBy,
  @Semantics.systemDateTime.createdAt: true
  created_at as CreatedAt,
  @Semantics.user.lastChangedBy: true
  last_changed_by as LastChangedBy,
  @Semantics.systemDateTime.lastChangedAt: true
  last_changed_at as LastChangedAt,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  local_last_changed_at as LocalLastChangedAt,
  _details
}
