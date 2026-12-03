@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZORN_PV_AGM
  provider contract transactional_query
  as projection on ZORN_RV_AGM

{
  key SapUUID,
      CompanyCode,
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
      _details : redirected to composition child ZORN_PV_AGM1
}
