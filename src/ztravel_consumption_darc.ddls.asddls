@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'travel Consumption Entity'
@Metadata.ignorePropagatedAnnotations: true

@Search.searchable: true
@Metadata.allowExtensions: true


define root view entity ztravel_consumption_darc
  provider contract transactional_query
  as projection on ztravel_root_darc
{
  key     TravelUuid,
          TravelId,

          @Search.defaultSearchElement: true
          @Search.ranking: #MEDIUM
          @Search.fuzzinessThreshold: 0.8
          @ObjectModel.text.element: [ 'AgencyName' ]
          @UI: { textArrangement: #TEXT_LAST }
          AgencyId,
          _Agency.Name              as AgencyName,

          @Search.defaultSearchElement: true
          @Search.ranking: #MEDIUM
          @Search.fuzzinessThreshold: 0.8
          @ObjectModel.text.element: [ 'CustomerName' ]
          @UI: { textArrangement: #TEXT_LAST }
          CustomerId,
          _Customer.LastName        as CustomerName,

          BeginDate,
          EndDate,
          @Semantics.amount.currencyCode: 'CurrencyCode'
          BookingFee,
          @Semantics.amount.currencyCode: 'CurrencyCode'
          TotalPrice,


          //SADL - Service Adaptation Description Language
          @EndUserText.label: 'Vat Included'
          @Semantics.amount.currencyCode: 'CurrencyCode'
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_VIRT_ELEMENT_DARC'
  virtual PriceWitVat : /dmo/total_price,


          CurrencyCode,
          Description,

          @ObjectModel.text.element: [ 'OverallStatusText' ]
          OverallStatus,
          _OverallStatus._Text.Text as OverallStatusText : localized,

          @Semantics.systemDateTime.localInstanceLastChangedAt: true
          LocalLastChangedAt,
          @Semantics.systemDateTime.lastChangedAt: true
          LastChangedAt,
          /* Associations */
          _Agency,
          _Currency,
          _Customer,
          _OverallStatus
}
