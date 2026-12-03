@AccessControl.authorizationCheck: #NOT_REQUIRED
@AbapCatalog.viewEnhancementCategory: [#NONE]
@EndUserText.label: 'Value Help - Source Of Cost'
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
define view entity ZORN_VH_SC_COST
  as select distinct from I_CompanyCode as A
{
      @UI.lineItem: [{ position: 10, importance: #HIGH }]
      @ObjectModel.text.element: [ 'Description' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
      @EndUserText.label: 'Code'
  key 'Indirect Division' as Code,

      @UI.lineItem: [{ position: 20, importance: #HIGH }]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #MEDIUM
      @Semantics.text: true
      @EndUserText.label: 'Description'
  key 'Indirect Division' as Description
}
union all select distinct from I_CompanyCode as A
{
  key 'Division Blank' as Code,
  key 'Division Blank' as Description
}
