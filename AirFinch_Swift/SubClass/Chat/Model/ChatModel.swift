//
//  ChatModel.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 12/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import Foundation
import SwiftyJSON

class ChatModel {

    var listId : Int!
    var orderId : Int!
    var orderStatus : String!
    var admin_claim_status : String!
    var result : [ChatResultModel]!
    var status : Bool!
    var type : String!
    var userId : Int!
    var userName : String!
    var account_status : String!
    
    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        listId = json["list_id"].intValue
        orderId = json["order_id"].intValue
        orderStatus = json["order_status"].stringValue
        admin_claim_status = json["admin_claim_status"].stringValue
        result = [ChatResultModel]()
        let resultArray = json["result"].arrayValue
        for resultJson in resultArray{
            let value = ChatResultModel(fromJson: resultJson)
            result.append(value)
        }
        status = json["status"].boolValue
        type = json["type"].stringValue
        userId = json["user_id"].intValue
        userName = json["user_name"].stringValue
        account_status = json["account_status"].stringValue

        
    }
}
class ChatResultModel {

    var chatId : Int!
    var date : Int!
    var message : String!
    var time : Int!
    var userId : Int!
    var userImage : String!
    var userName : String!
    var audioDuration: String!
    var chatType: String!
    var upload_audio: String!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        chatId = json["chat_id"].intValue
        date = json["date"].intValue
        message = json["message"].stringValue
        time = json["time"].intValue
        userId = json["user_id"].intValue
        userImage = json["user_image"].stringValue
        userName = json["user_name"].stringValue
        chatType = json["chat_type"].stringValue
        audioDuration = json["audio_duration"].stringValue
        upload_audio = json["upload_audio"].stringValue
    }
}
class SendChatModel {

    var result : ChatResultModel!
    var status : Bool!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        if let resultArray = json["result"].dictionary {
            result = ChatResultModel(fromJson: json["result"])
        }
        status = json["status"].boolValue
    }
}
class SocketChatModel {

    var inquiry: Int!
    var listing: Int!
    var message: String!
    var receiver: Int!
    var sender: Int!
    var audioDuration: String!
    var chatType: String!
    var upload_audio: String!

    init(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        listing = json["listing"].intValue
        inquiry = json["inquiry"].intValue
        message = json["message"].stringValue
        receiver = json["receiver"].intValue
        sender = json["sender"].intValue
        chatType = json["chat_type"].stringValue
        audioDuration = json["audio_duration"].stringValue
        upload_audio = json["upload_audio"].stringValue
    }
}
