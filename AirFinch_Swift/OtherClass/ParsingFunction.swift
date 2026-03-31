//
//  ParsingFunction.swift
//  AirFinch_Swift
//
//  Created by BTMani on 23/03/18.
//  Copyright © 2018 BTMani. All rights reserved.
//

import UIKit
import Alamofire
import Foundation
import SwiftyJSON
import SystemConfiguration

public typealias Parameters = [String: Any]

class ParsingFunction: NSObject {
    var blockResponse = Bool()
    
    // POST METHOD
    public func ParsingFunctionCall(subURl: NSString, params: Parameters?, onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void)
    {
        let BaseUrl = siteurl+(subURl as String)
        
        var headers:HTTPHeaders? = nil
        if UserDefaultModule.shared.getLoginData().token != nil {
            headers = self.getHeaders()
            print("headerforauth:\(UserDefaultModule.shared.getLoginData().token)")
        }
        
        var parameters = params
        parameters?.merge(REST_AUTH){(_, new) in new}
        parameters?.merge(TIME_REGION){(_, new) in new}
        print("Locale.current.regionCode:\(Locale.current.regionCode)")
        print("TimeZone.current.regionCode:\(TimeZone.current)")
        
        print("BASE URL : \(siteurl+(subURl as String))")
        print("PARAMETER : \(parameters)")
        
        
        
        
        //webservice call
        if let encodedURL = BaseUrl.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) {
           // AF.request(encodedURL, method: .post, parameters: params, encoding: URLEncoding.httpBody).responseJSON { response in
          
            AF.request(BaseUrl, method: .post, parameters: parameters, headers: headers).responseJSON { response in
            
                switch response.result {
                case .success:
                    do {
                        guard let data = response.data else {
                            return
                        }
                        let jsonResponse = try JSONSerialization.jsonObject(with: data, options: []) as? [String:AnyObject]
                        success(jsonResponse! as NSDictionary)
                        
                        
                        print("jsonResponse[status]\(jsonResponse?["status"])")
                        print("jsonResponse[status]_stringValue\(jsonResponse?["status"])")
                        
                        
                        let status = jsonResponse?["status"]
                        
                        if status as! String == "error"{
                            let appDelegate = UIApplication.shared.delegate as! AppDelegate

                            print("daddy:\(jsonResponse!["status"])")
                            
                            UserDefaultModule().deleteUser()
                            let message = "\(jsonResponse?["message"])"
                            let actionSheet = UIAlertController(title: nil, message: message, preferredStyle: .alert)
                            let delete = UIAlertAction(title: (Utility().language().value(forKey: "OK") as? String ?? "OK").capitalized, style: .default, handler: { (action) -> Void in
                                
//                                appDelegate.setInitialViewController(initialView: SigninFrontPage())
                                appDelegate.pushToSigninPage()
                            })

                            actionSheet.addAction(delete)
                            appDelegate.window?.rootViewController?.present(actionSheet, animated: true, completion: nil)
                        }
                        
                        
                    }
                    catch {
                        print("JSONSerialization error:", error)
                    }
                    break
                case .failure(let error):
                    print("FAILURE RESPONSE: \(error.localizedDescription)")
                    print("FAILURE CODE: \(error._code)")
                    let appDelegate = UIApplication.shared.delegate as! AppDelegate
                    
                    if error.localizedDescription ?? "" == "The Internet connection appears to be offline." || error.localizedDescription ?? "" == "Could not connect to the server." || error.localizedDescription == "URLSessionTask failed with error: The Internet connection appears to be offline." {
                        let alertController = UIAlertController(title: Utility().language().value(forKey: "network_error") as? String ?? "", message: Utility().language().value(forKey: "neterror") as? String ?? "", preferredStyle: .actionSheet)
                        
                        let okAction = UIAlertAction(title: Utility().language().value(forKey: "cancel") as? String ?? "", style: .cancel, handler: nil)
                        let settingAction = UIAlertAction(title: Utility().language().value(forKey: "setting") as? String ?? "", style: UIAlertAction.Style.default) {
                            UIAlertAction in
                            UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!, options: [:], completionHandler: nil)
                        }
                        alertController.addAction(settingAction)
                        alertController.addAction(okAction)
                        appDelegate.window?.rootViewController?.present(alertController, animated: true, completion: nil)
                    }
                    failure(error)
                }
            }
            
        }
        
    }
    
    public func WithOutParamParsingFunctionCall(subURl: NSString, onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void) {
        let BaseUrl = siteurl+(subURl as String)
        
        var parameters : Parameters?
        parameters?.merge(REST_AUTH){(_, new) in new}
        parameters?.merge(TIME_REGION){(_, new) in new}

        
        var headers:HTTPHeaders? = nil
        if UserDefaultModule.shared.getLoginData().token != nil {
            headers = self.getHeaders()
            print("headerforauth:\(UserDefaultModule.shared.getLoginData().token ?? "")")
        }
        
        print("BASE URL : \(siteurl+(subURl as String))")
        print("PARAMETER : \(parameters)")
        
        
        if Utility().isConnectedToNetwork(){
            //webservice call
           // AF.request(BaseUrl, method: .post, parameters: nil, encoding: URLEncoding.httpBody).responseJSON { response in
    
                 
            AF.request(BaseUrl, method: .post, parameters: parameters, headers: headers).responseJSON { response in
                
                
                switch response.result {
                case .success:
                    do {
                        guard let data = response.data else {
                            return
                        }
                        let jsonResponse = try JSONSerialization.jsonObject(with: data, options: []) as? [String:AnyObject]
                        success(jsonResponse! as NSDictionary)
                        
                        print("jsonResponse[status]\(jsonResponse?["status"])")
                        print("jsonResponse[status]_stringValue\(jsonResponse?["status"])")
                        
                        
                        let status = jsonResponse?["status"]
                        if status as! String == "error"{
                            
                            print("daddy:\(jsonResponse!["status"])")
                            let appDelegate = UIApplication.shared.delegate as! AppDelegate

                            UserDefaultModule().deleteUser()
                            let message = "\(jsonResponse?["message"])"
                            let actionSheet = UIAlertController(title: nil, message: message, preferredStyle: .alert)
                            let delete = UIAlertAction(title: (Utility().language().value(forKey: "OK") as? String ?? "OK").capitalized, style: .default, handler: { (action) -> Void in
                                
//                                appDelegate.setInitialViewController(initialView: SigninFrontPage())
                                appDelegate.pushToSigninPage()
                            })

                            actionSheet.addAction(delete)
                            appDelegate.window?.rootViewController?.present(actionSheet, animated: true, completion: nil)
                        }
                        
                    }
                    catch {
                        print("JSONSerialization error:", error)
                    }
                    break
                case .failure(let error):
                    print("FAILURE RESPONSE: \(error.localizedDescription)")
                    print("FAILURE CODE: \(error._code)")
                    failure(error)
                }
            }
        }
    }
    public func postDataCall(subURl: String, params: Parameters, onSuccess success: @escaping (JSON) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void)
    {
        let BaseUrl = siteurl+(subURl as String)
        
        var headers:HTTPHeaders? = nil
        if UserDefaultModule.shared.getLoginData().token != nil {
            headers = self.getHeaders()
            print("headerforauth:\(UserDefaultModule.shared.getLoginData().token ?? "")")
        }
        
        var parameters = params
        parameters.merge(REST_AUTH){(_, new) in new}
        parameters.merge(TIME_REGION){(_, new) in new}

        
        print("BASE URL : \(siteurl+subURl)")
        print("PARAMETER : \(parameters)")
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        AF.request(BaseUrl, method: .post, parameters: parameters, headers: headers).responseJSON { response in
            
            switch response.result {
            case .success:
                do {
                    let jsonResponse = try JSON.init(data: response.data!)
                    print("RESPONSE : \(jsonResponse)")
                    success(jsonResponse)
                    
                    let status = jsonResponse["status"]
                    print("jsonResponse[status]\(jsonResponse["status"])")
                    print("jsonResponse[status]_stringValue\(jsonResponse["status"])")
                   // if jsonResponse["status"].boolValue == false {
                    if status == "false" {
                        if jsonResponse["message"].stringValue == "Your account is blocked, please contact Admin to unblock" {
                            let alertController = UIAlertController(title: "Ampersand: Rent & Share", message: jsonResponse["message"].stringValue, preferredStyle: .actionSheet)
                            
                            let okAction = UIAlertAction(title: "OK", style: UIAlertAction.Style.default) {
                                UIAlertAction in
                                NSLog("OK Pressed")
                                
//                                appDelegate.setInitialViewController(initialView: SigninFrontPage())
                                appDelegate.pushToSigninPage()
                            }
                            
                            alertController.addAction(okAction)
                            appDelegate.window?.rootViewController?.present(alertController, animated: true, completion: nil)
                        }
                    }
                    else if status == "error"{
                        
                        print("daddy:\(jsonResponse["status"])")
                        
                        UserDefaultModule().deleteUser()
                        let message = "\(jsonResponse["message"])"
                        var message_content_title = ""
                        var message_content = ""
                        if message.contains("Your account has been blocked"){
                            message_content_title = Utility().language().value(forKey: "block_title") as? String ?? ""
                            message_content = Utility().language().value(forKey: "del_content") as? String ?? ""
                        }else{
                            message_content_title = ""
                            message_content = message
                        }
                        let actionSheet = UIAlertController(title: message_content_title , message: message_content, preferredStyle: .actionSheet)
                        let delete = UIAlertAction(title: (Utility().language().value(forKey: "OK") as? String ?? "OK").capitalized, style: .default, handler: { (action) -> Void in
                            
                            //                            appDelegate.setInitialViewController(initialView: SigninFrontPage())
                            appDelegate.pushToSigninPage()
                            
                        })
                        
                        actionSheet.addAction(delete)
                        appDelegate.window?.rootViewController?.present(actionSheet, animated: true, completion: nil)
                    }
                    else {
                        let jsonResponse = try JSON.init(data: response.data!)
                        print("RESPONSE : \(jsonResponse)")
//                        success(jsonResponse)
                    }
                }
                catch {
                    print("JSONSerialization error:", error)
                }
                break
            case .failure(let error):
                print("FAILURE RESPONSE: \(error.localizedDescription)")
                print("FAILURE CODE: \(error._code)")
                if error.localizedDescription == "The Internet connection appears to be offline." || error.localizedDescription == "Could not connect to the server." || error.localizedDescription == "URLSessionTask failed with error: The Internet connection appears to be offline." {
                    let alertController = UIAlertController(title: Utility().language().value(forKey: "network_error") as? String ?? "", message: Utility().language().value(forKey: "neterror") as? String ?? "", preferredStyle: .actionSheet)
                    
                    let okAction = UIAlertAction(title: Utility().language().value(forKey: "cancel") as? String ?? "", style: .cancel, handler: nil)
                    let settingAction = UIAlertAction(title: Utility().language().value(forKey: "setting") as? String ?? "", style: UIAlertAction.Style.default) {
                        UIAlertAction in
                        UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!, options: [:], completionHandler: nil)
                    }
                    alertController.addAction(settingAction)
                    alertController.addAction(okAction)
                    appDelegate.window?.rootViewController?.present(alertController, animated: true, completion: nil)
                }
                failure(error)
            }
        }
    }
    public func postCall(subURl: String, params: Parameters, onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void)
    {
        let BaseUrl = siteurl+(subURl as String)
        
        var headers:HTTPHeaders? = nil
        if UserDefaultModule.shared.getLoginData().token != nil {
            headers = self.getHeaders()
            print("headerforauth:\(UserDefaultModule.shared.getLoginData().token ?? "")")
        }
        
        var parameters = params
        parameters.merge(REST_AUTH){(_, new) in new}
        parameters.merge(TIME_REGION){(_, new) in new}

        
        print("BASE URL : \(siteurl+subURl)")
        print("PARAMETER : \(parameters)")
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        
        if Utility().isConnectedToNetwork(){
            //webservice call
           // AF.request(BaseUrl, method: .post, parameters: params, encoding: URLEncoding.httpBody).responseJSON { response in
            
            AF.request(BaseUrl, method: .post, parameters: parameters, headers: headers).responseJSON { response in
            
            
                switch response.result {
                case .success:
                    do {
                        guard let data = response.data else {
                            return
                        }
                        let jsonResponse = try JSONSerialization.jsonObject(with: data, options: []) as? [String:AnyObject]
                        success(jsonResponse! as NSDictionary)
                        
                        print("jsonResponse[status]\(jsonResponse?["status"])")
                        print("jsonResponse[status]_stringValue\(jsonResponse?["status"])")
                        let status = jsonResponse?["status"]
                        if status as! String == "error"{
                            
                            print("daddy:\(jsonResponse!["status"])")
                            let appDelegate = UIApplication.shared.delegate as! AppDelegate

                            UserDefaultModule().deleteUser()
                            let message = "\(jsonResponse?["message"])"
                            let actionSheet = UIAlertController(title: nil, message: message, preferredStyle: .alert)
                            let delete = UIAlertAction(title: (Utility().language().value(forKey: "OK") as? String ?? "OK").capitalized, style: .default, handler: { (action) -> Void in
                                
//                                appDelegate.setInitialViewController(initialView: SigninFrontPage())
                                appDelegate.pushToSigninPage()
                            })

                            actionSheet.addAction(delete)
                            appDelegate.window?.rootViewController?.present(actionSheet, animated: true, completion: nil)
                        }
                        
                        
                    }
                    catch {
                        print("JSONSerialization error:", error)
                    }
                    break
                case .failure(let error):
                    print("FAILURE RESPONSE: \(error.localizedDescription)")
                    print("FAILURE CODE: \(error._code)")
                    failure(error)
                }
            }
        }
    }
    
    func getHeaders() -> HTTPHeaders {
        let headers: HTTPHeaders = [
        
            "Authorization": UserDefaultModule.shared.getLoginData().token,
            "Content-Type": "application/x-www-form-urlencoded"
        ]
        return headers
    }
}


