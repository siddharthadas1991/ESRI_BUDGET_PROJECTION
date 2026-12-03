@AccessControl.authorizationCheck: #NOT_REQUIRED
@AbapCatalog.viewEnhancementCategory: [#NONE]
@EndUserText.label: 'Value Help - Fiscal Year'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.dataCategory: #VALUE_HELP
@ObjectModel.representativeKey: 'FiscalYear'
@ObjectModel.usageType: {
  serviceQuality: #A,
  sizeCategory:   #L,
  dataClass:      #MASTER
}
@Search.searchable: true
define view entity ZORN_VH_FISCALYR
  as select distinct from I_FiscalYear as A
{  
    @UI.lineItem: [{ position: 10, importance: #HIGH }] 
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
      @EndUserText.label: 'FiscalYear'
  key A.FiscalYear as FiscalYear
} 
