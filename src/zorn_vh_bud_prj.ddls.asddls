@AccessControl.authorizationCheck: #NOT_REQUIRED
@AbapCatalog.viewEnhancementCategory: [#NONE]
@EndUserText.label: 'Value Help - Budget-Projection'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.dataCategory: #VALUE_HELP
@ObjectModel.representativeKey: 'Code'
@ObjectModel.resultSet.sizeCategory: #XS 
@ObjectModel.usageType: {
  serviceQuality: #A,
  sizeCategory:   #L,
  dataClass:      #MASTER
}
@Search.searchable: true
define view entity ZORN_VH_BUD_PRJ
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T( p_domain_name: 'ZORN_DM_BUDPRJ' ) as A
{  
    @UI.lineItem: [{ position: 10, importance: #HIGH }]
      @ObjectModel.text.element: [ 'Description' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
      @EndUserText.label: 'Code'
  key A.value_low as Code,

      @UI.lineItem: [{ position: 20, importance: #HIGH }]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #MEDIUM
      @Semantics.text: true
      @EndUserText.label: 'Description'
   key A.text as Description
} 
