//
//  SocketIOManagerExample.swift
//  AirFinch_Swift
//
//  Created by HTS-SERVICETEAM on 04/03/19.
//  Copyright © 2019 BTMani. All rights reserved.
//

import Foundation
import SocketIO
import SwiftyJSON

//var Socket = SocketManager(socketURL: URL(string: socketurl)!, config: [.log(true), .compress])
let Socket = SocketManager(socketURL: URL(string: socketurl)!, config: [.compress, .forceWebsockets(true)])
//var isConnected = false

protocol socketClassDelegate {
    func gotSocketInfo(dict: Array<Any>)
}

class SocketClass{
    static let sharedInstance = SocketClass()
    var delegate : socketClassDelegate?
    var parameterData = String()
    var isConnected: Bool = false
    
    func connect1(){
        if !isConnected {
            Socket.defaultSocket.connect()
            Socket.defaultSocket.on(clientEvent: .connect) { data, ack in
                if !self.isConnected{
                    print("Socket Connected Successfully")
                    print("data : \(data)")
                    self.isConnected = true
                    self.addHandler()
                    self.ping()
                }
            }
        }
    }
    
    func disconnect(){
        if isConnected {
            self.offSocket()
            isConnected = false
            Socket.defaultSocket.disconnect()
        }
    }
    
    func offSocket(){
        Socket.defaultSocket.off("message")
        Socket.defaultSocket.off("messageTyping")
    }
    
    func connectChat(messageID: String){
        let requestDict = NSMutableDictionary()
        requestDict.setValue(messageID, forKey: "joinId")
        Socket.defaultSocket.emit("join", requestDict)
    }
    
    func ping()  {
        Socket.defaultSocket.emit("ping","")
    }
    
    func sendMsg(requestDict:NSDictionary) {
        
        print("socket_status_socketpage:\(self.isConnected)")
        print("SEND MSG \(requestDict)")
        Socket.defaultSocket.emit("message", requestDict)
    }
    
    func sendTypingStatus(requestDict:NSDictionary) {
        Socket.defaultSocket.emit("messageTyping", requestDict)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            let requestVal = requestDict
            requestVal.setValue("untype", forKey: "message")
            self.stopTypingStatus(requestDict: requestVal)
        }
    }
    
    func stopTypingStatus(requestDict:NSDictionary) {
        print("MSG STOPED : \(requestDict)")
        Socket.defaultSocket.emit("messageTyping", requestDict)
    }
    
    func parameterValue(parameterData : String){
        
    }
    
    // Response for receive, read message
    func addHandler() {
        print("add Handler is worked")
        Socket.defaultSocket.on("messageTyping", callback: { (data, ack) -> Void in
            let chatData = data as Array
            print("Message Typing:: \(chatData)")
            self.delegate?.gotSocketInfo(dict: chatData)
        })
        
        Socket.defaultSocket.on("message", callback: { (data, ack) -> Void in
            let chatData = data as Array
            print("received msg: \(chatData)")
            print("socket_status_receiverside:\(self.isConnected)")
            self.delegate?.gotSocketInfo(dict: chatData)
        })
    }
}
