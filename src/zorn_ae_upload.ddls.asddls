@EndUserText.label: 'Budget Upload - Popup'
define root abstract entity ZORN_AE_UPLOAD
{
  @UI.hidden: true
  Dummy : abap_boolean;

  _File : association [1] to ZORN_AE_FILE on 1 = 1;
}
