//
//  InboxModel.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 12/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import Foundation
import SwiftyJSON

class InboxModel {
    var result : [InboxResultModel]!
    var status : Bool!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        result = [InboxResultModel]()
        let resultArray = json["result"].arrayValue
        for resultJson in resultArray{
            let value = InboxResultModel(fromJson: resultJson)
            result.append(value)
        }
        status = json["status"].boolValue
    }
}

class InboxResultModel {

    var date : String!
    var durationType : String!
    var endDate : Int!
    var expiryStatus : Bool!
    var lastMessage : String!
    var listId : String!
    var listImage : String!
    var listName : String!
    var messageId : String!
    var read : Bool!
    var startDate : Int!
    var status : String!
    var time : String!
    var type : String!
    var userId : Int!
    var userImage : String!
    var userName : String!
    var chatType : String!
    var account_status : String!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        date = json["date"].stringValue
        durationType = json["duration_type"].stringValue
        endDate = json["end_date"].intValue
        expiryStatus = json["expiry_status"].boolValue
        lastMessage = json["last_message"].stringValue
        listId = json["list_id"].stringValue
        listImage = json["list_image"].stringValue
        listName = json["list_name"].stringValue
        messageId = json["message_id"].stringValue
        read = json["read"].boolValue
        startDate = json["start_date"].intValue
        status = json["status"].stringValue
        time = json["time"].stringValue
        type = json["type"].stringValue
        userId = json["user_id"].intValue
        userImage = json["user_image"].stringValue
        userName = json["user_name"].stringValue
        chatType = json["chat_type"].stringValue
        account_status = json["account_status"].stringValue
    }
}
