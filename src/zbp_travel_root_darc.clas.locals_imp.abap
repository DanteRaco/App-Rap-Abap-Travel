CLASS lhc_Travel DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Travel RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Travel RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Travel RESULT result.

    METHODS AcceptTravel FOR MODIFY
      IMPORTING keys FOR ACTION Travel~AcceptTravel RESULT result.

    METHODS DeductDiscount FOR MODIFY
      IMPORTING keys FOR ACTION Travel~DeductDiscount RESULT result.

    METHODS reCalTotalPrice FOR MODIFY
      IMPORTING keys FOR ACTION Travel~reCalTotalPrice.

    METHODS RejectTravel FOR MODIFY
      IMPORTING keys FOR ACTION Travel~RejectTravel RESULT result.

    METHODS CalculateTotalPrice FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Travel~CalculateTotalPrice.

    METHODS SetStatusOpen FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Travel~SetStatusOpen.

    METHODS SetTravelNumber FOR DETERMINE ON SAVE
      IMPORTING keys FOR Travel~SetTravelNumber.

    METHODS ValidateAgency FOR VALIDATE ON SAVE
      IMPORTING keys FOR Travel~ValidateAgency.

    METHODS ValidateCustomer FOR VALIDATE ON SAVE
      IMPORTING keys FOR Travel~ValidateCustomer.

    METHODS ValidateDateRange FOR VALIDATE ON SAVE
      IMPORTING keys FOR Travel~ValidateDateRange.

ENDCLASS.

CLASS lhc_Travel IMPLEMENTATION.

  METHOD get_instance_features.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD AcceptTravel.
  ENDMETHOD.

  METHOD DeductDiscount.
  ENDMETHOD.

  METHOD reCalTotalPrice.
  ENDMETHOD.

  METHOD RejectTravel.
  ENDMETHOD.

  METHOD CalculateTotalPrice.
  ENDMETHOD.

  METHOD SetStatusOpen.
  ENDMETHOD.

  METHOD SetTravelNumber.
  ENDMETHOD.

  METHOD ValidateAgency.
  ENDMETHOD.

  METHOD ValidateCustomer.
  ENDMETHOD.

  METHOD ValidateDateRange.
  ENDMETHOD.

ENDCLASS.
