CLASS lhc_Travel DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    CONSTANTS:
      BEGIN OF travel_status,
        open     TYPE c LENGTH 1 VALUE 'O',
        accepted TYPE c LENGTH 1 VALUE 'A',
        rejected TYPE c LENGTH 1 VALUE 'X',
      END OF travel_status.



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

    READ ENTITIES OF ztravel_root_darc IN LOCAL MODE
         ENTITY Travel
         FIELDS ( OverallStatus )
         WITH CORRESPONDING #( keys )
         RESULT DATA(lt_travels)
         FAILED failed.

    result = VALUE #(  FOR travel IN lt_travels (

                %tky = travel-%tky
                %field-BookingFee = COND #( WHEN travel-OverallStatus = travel_status-accepted
                                            THEN if_abap_behv=>fc-f-read_only
                                            ELSE if_abap_behv=>fc-f-unrestricted  )

                %action-AcceptTravel = COND #( WHEN travel-OverallStatus = travel_status-accepted
                                               THEN if_abap_behv=>fc-o-disabled
                                               ELSE if_abap_behv=>fc-o-enabled  )

                %action-RejectTravel = COND #( WHEN travel-OverallStatus = travel_status-rejected
                                               THEN if_abap_behv=>fc-o-disabled
                                               ELSE if_abap_behv=>fc-o-enabled )

                %action-DeductDiscount = COND #( WHEN travel-OverallStatus = travel_status-accepted
                                                 THEN if_abap_behv=>fc-o-disabled
                                                 ELSE if_abap_behv=>fc-o-enabled  )
                                                                                          ) ).




  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.


  ENDMETHOD.

  METHOD AcceptTravel.


    MODIFY ENTITIES OF ztravel_root_darc IN LOCAL MODE
        ENTITY Travel
        UPDATE
        FIELDS ( OverallStatus )
        WITH VALUE #( FOR key IN keys ( %tky = key-%tky
                                        OverallStatus = travel_status-accepted ) ).

    READ ENTITIES OF ztravel_root_darc IN LOCAL MODE
        ENTITY Travel
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_travels).

    result = VALUE #( FOR travel IN lt_travels ( %tky = travel-%tky
                                                 %param = travel ) ).


  ENDMETHOD.

  METHOD DeductDiscount.

    DATA travels_for_update TYPE TABLE FOR UPDATE ztravel_root_darc.
    DATA(keys_valid_discount) = keys.

    LOOP AT keys_valid_discount ASSIGNING FIELD-SYMBOL(<key_valid_disc>)
            WHERE %param-discount_percent IS INITIAL
               OR %param-discount_percent > 100
               OR %param-discount_percent <= 0.

      APPEND VALUE #( %tky = <key_valid_disc>-%tky ) TO failed-travel.
      APPEND VALUE #( %tky = <key_valid_disc>-%tky
                      %msg = NEW /dmo/cm_flight_messages( textid   = /dmo/cm_flight_messages=>discount_invalid
                                                          severity = if_abap_behv_message=>severity-error )
                      %op-%action-deductdiscount = if_abap_behv=>mk-on ) TO reported-travel.
      DATA(lv_error) = abap_true.
    ENDLOOP.


    CHECK lv_error NE abap_true.

    READ ENTITIES OF ztravel_root_darc IN LOCAL MODE
       ENTITY Travel
       FIELDS ( BookingFee )
       WITH CORRESPONDING #( keys )
       RESULT DATA(lt_travels).

    DATA percentage TYPE decfloat16.

    LOOP AT lt_travels ASSIGNING FIELD-SYMBOL(<travel>).

      DATA(discount_percentage) = keys[ KEY id %tky = <travel>-%tky ]-%param-discount_percent.
      percentage = discount_percentage / 100.
      DATA(reduced_fee) = <travel>-BookingFee * ( 1 - percentage ).

      APPEND VALUE #( %tky    = <travel>-%tky
                      BookingFee = reduced_fee ) TO travels_for_update.

    ENDLOOP.

    MODIFY ENTITIES OF ztravel_root_darc IN LOCAL MODE
        ENTITY Travel
        UPDATE
        FIELDS ( BookingFee )
        WITH travels_for_update.

    READ ENTITIES OF ztravel_root_darc IN LOCAL MODE
        ENTITY Travel
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_travels_with_discount).

    result = VALUE #( FOR travel IN lt_travels_with_discount ( %tky = travel-%tky
                                                               %param = travel ) ).

  ENDMETHOD.

  METHOD reCalTotalPrice.

  ENDMETHOD.

  METHOD RejectTravel.

    MODIFY ENTITIES OF ztravel_root_darc IN LOCAL MODE
        ENTITY Travel
        UPDATE
        FIELDS ( OverallStatus )
        WITH VALUE #( FOR key IN keys ( %tky = key-%tky
                                        OverallStatus = travel_status-rejected ) ).

    READ ENTITIES OF ztravel_root_darc IN LOCAL MODE
        ENTITY Travel
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_travels).

    result = VALUE #( FOR travel IN lt_travels ( %tky = travel-%tky
                                                 %param = travel ) ).


  ENDMETHOD.

  METHOD CalculateTotalPrice.

    MODIFY ENTITIES OF ztravel_root_darc IN LOCAL MODE
        ENTITY Travel
        EXECUTE reCalTotalPrice
        FROM CORRESPONDING #( keys ).

  ENDMETHOD.

  METHOD SetStatusOpen.

    READ ENTITIES OF ztravel_root_darc IN LOCAL MODE
         ENTITY Travel
         FIELDS ( OverallStatus )
         WITH CORRESPONDING #( keys )
         RESULT DATA(lt_travels).

    DELETE lt_travels WHERE OverallStatus IS NOT INITIAL.

    CHECK lt_travels IS NOT INITIAL.

    MODIFY ENTITIES OF ztravel_root_darc IN LOCAL MODE
    ENTITY Travel
    UPDATE
    FIELDS ( OverallStatus )
    WITH VALUE #( FOR travel IN lt_travels ( %tky = travel-%tky
                                    OverallStatus = travel_status-open ) ).

  ENDMETHOD.

  METHOD SetTravelNumber.

    READ ENTITIES OF ztravel_root_darc IN LOCAL MODE
          ENTITY Travel
          ALL FIELDS
          WITH CORRESPONDING #( keys )
          RESULT DATA(lt_travels).

    DELETE lt_travels WHERE TravelId IS NOT INITIAL.

    CHECK lt_travels IS NOT INITIAL.

    SELECT SINGLE
    FROM  ztravel_darc
    FIELDS MAX( travel_id )
    INTO @DATA(lv_max_travelid).

    MODIFY ENTITIES OF ztravel_root_darc IN LOCAL MODE
    ENTITY Travel
    UPDATE
    FIELDS ( TravelId )
    WITH VALUE #( FOR travel IN lt_travels INDEX INTO i
                                    ( %tky = travel-%tky
                                    TravelId = lv_max_travelid + i ) ).

  ENDMETHOD.

  METHOD ValidateAgency.
  ENDMETHOD.

  METHOD ValidateCustomer.
  ENDMETHOD.

  METHOD ValidateDateRange.
  ENDMETHOD.

ENDCLASS.
