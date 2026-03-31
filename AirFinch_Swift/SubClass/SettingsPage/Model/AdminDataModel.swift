//
//  AdminDataModel.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 27/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import Foundation
import SwiftyJSON

class AdminDataModel{
    var result : AdminDataResultModel!
    var status : Bool!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        let resultJson = json["result"]
        if !resultJson.isEmpty{
            result = AdminDataResultModel(fromJson: resultJson)
        }
        status = json["status"].boolValue
    }
}
class AdminDataResultModel{
    var contactHost : String!
    var contactDetails : ContactDetailModel!
    var countryCode : String!
    var help : String!
    var hourlyBook : String!
    var policies : String!
    var reservation : String!
    var serviceFee : [ServiceFeeModel]!
    var termsConditions : TermsConditionModel!
    var expressUrl : String!
    
    //Minimum Rental Price
    var minimum_rental : String!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        contactHost = json["Contact host"].stringValue
        let contactDetailsJson = json["contact_details"]
        if !contactDetailsJson.isEmpty{
            contactDetails = ContactDetailModel(fromJson: contactDetailsJson)
        }
        countryCode = json["country_code"].stringValue
        help = json["Help"].stringValue
        hourlyBook = json["hourly_book"].stringValue
        policies = json["Policies"].stringValue
        reservation = json["Reservation"].stringValue
        expressUrl = json["connect_url"].stringValue
        serviceFee = [ServiceFeeModel]()
        let serviceFeeArray = json["service_fee"].arrayValue
        
        //Minimum Rental Price
        minimum_rental = json["minimum_rental"].stringValue
        
        for serviceFeeJson in serviceFeeArray{
            let value = ServiceFeeModel(fromJson: serviceFeeJson)
            serviceFee.append(value)
        }
        let termsConditionsJson = json["terms_conditions"]
        if !termsConditionsJson.isEmpty{
            termsConditions = TermsConditionModel(fromJson: termsConditionsJson)
        }
    }
}
class TermsConditionModel{
    var mainContent : String!
    var subContent : String!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        mainContent = json["main_content"].stringValue
        subContent = json["sub_content"].stringValue
    }
}
class ServiceFeeModel{
    var maxValue : String!
    var minValue : String!
    var percentage : String!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        maxValue = json["max_value"].stringValue
        minValue = json["min_value"].stringValue
        percentage = json["percentage"].stringValue
    }
}
class ContactDetailModel{
    var address : String!
    var email : String!
    var phone : String!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        address = json["address"].stringValue
        email = json["email"].stringValue
        phone = json["phone"].stringValue
    }
}

