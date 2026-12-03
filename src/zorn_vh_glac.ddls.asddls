@AccessControl.authorizationCheck: #NOT_REQUIRED
@AbapCatalog.viewEnhancementCategory: [#NONE]
@EndUserText.label: 'VH - G/L Account'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.dataCategory: #VALUE_HELP
@ObjectModel.representativeKey: 'GLAccount'
@ObjectModel.usageType: {
  serviceQuality: #A,
  sizeCategory:   #L,
  dataClass:      #MASTER
}
@Search.searchable: true
define view entity ZORN_VH_GLAC
  as select from I_GLAccount as A
  association [0..1] to I_GLAccountText as _Text
    on  _Text.ChartOfAccounts = A.ChartOfAccounts
    and _Text.GLAccount       = A.GLAccount
    and _Text.Language        = $session.system_language
{
      @UI.lineItem: [{ position: 10, importance: #HIGH }]
      @ObjectModel.text.element: [ 'GLAccountLongName' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
  key A.GLAccount,

      @UI.lineItem: [{ position: 20, importance: #HIGH }]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #MEDIUM
      @Semantics.text: true
   key   _Text.GLAccountLongName,

      @UI.lineItem: [{ position: 30, importance: #MEDIUM }]
      @Search.defaultSearchElement: true
  key A.ChartOfAccounts,

      _Text
}
