//
//  SettingModel.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 25/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import Foundation
import SwiftyJSON

class SettingModel {

    var result : String!
    var status : Bool!
    var type : String!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }

        result = json["result"].string ?? json["message"].rawString()
        status = json["status"].boolValue
        type = json["type"].stringValue
    }
}
class StripeupdateModel {

    var result : String!
    var status : String!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }

        result = json["result"].string ?? json["message"].rawString()
        status = json["status"].stringValue
    }
}

class SettingCurrencyModel {
    var currencylist : [Currencylist]!
    var defaultCurrency : String!
    var status : Bool!
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        currencylist = [Currencylist]()
        let currencylistArray = json["currencylist"].arrayValue
        for currencylistJson in currencylistArray{
            let value = Currencylist(fromJson: currencylistJson)
            currencylist.append(value)
        }
        defaultCurrency = json["default_currency"].stringValue
        status = json["status"].boolValue
    }
}
class Currencylist{
    var countryCode : String!
    var countryName : String!
    var currencyCode : String!
    var currencyId : String!
    var currencyName : String!
    var currencySymbol : String!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        countryCode = json["country_code"].stringValue
        countryName = json["country_name"].stringValue
        currencyCode = json["currency_code"].stringValue
        currencyId = json["currency_id"].stringValue
        currencyName = json["currency_name"].stringValue
        currencySymbol = json["currency_symbol"].stringValue
    }
}

class CheckStatusModel {
    var type : String!
    var message : String!
    var status : Bool!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        type = json["type"].stringValue
        message = json["message"].stringValue
        status = json["status"].boolValue
    }
}
