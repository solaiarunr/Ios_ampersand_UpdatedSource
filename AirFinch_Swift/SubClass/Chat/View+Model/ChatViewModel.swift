//
//  ChatViewModel.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 12/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import Foundation

class ChatViewModel {
    
    var chatModel: ChatModel?
    var sendChatModel: SendChatModel?


    public func getChatData(user_id: String,offset: String, limit: String, id: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = ["user_id":user_id, "offset":offset, "limit":limit, "id":id]
    
        ParsingFunction().postDataCall(subURl: get_Conversation_URL, params: parameter, onSuccess: { (result) in
            let rootclass = ChatModel.init(fromJson: result)
            self.chatModel = rootclass
            print(result)
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
    public func sendChatData(user_id: String,message: String, receiverId: String, listingId: String,id: String,chat_type: String, audio_duration: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = ["user_id":user_id, "message":message, "receiverId":receiverId, "listingId":listingId, "id": id, "chat_type": chat_type, "audio_duration": audio_duration]
//        let parameter: [String: Any] = ["user_id":user_id, "message":message, "receiverId":receiverId, "listingId":"", "id": id, "language": Utility.shared.getLanguageCode()]
    
        ParsingFunction().postDataCall(subURl: send_Conversation_URL, params: parameter, onSuccess: { (result) in
            let rootclass = SendChatModel.init(fromJson: result)
            self.sendChatModel = rootclass
            print(result)
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
//    public func sendChatData(user_id: String,message: String, receiverId: String, listingId: String,id: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
//
//        let parameter: [String: Any] = ["user_id":user_id, "message":message, "receiverId":receiverId, "listingId":listingId, "id": id]
//
//        ParsingFunction().postDataCall(subURl: send_Conversation_URL, params: parameter, onSuccess: { (result) in
//            let rootclass = SendChatModel.init(fromJson: result)
//            self.sendChatModel = rootclass
//            print(result)
//            success("Success")
//
//        }) { (error) in
//            print(error?.localizedDescription ?? "")
//            failure(error?.localizedDescription ?? "")
//        }
//    }
    
}
