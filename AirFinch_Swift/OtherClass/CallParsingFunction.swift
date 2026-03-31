//
//  CallParsingFunction.swift
//  AirFinch_Swift
//
//  Created by BTMani on 23/03/18.
//  Copyright © 2018 BTMani. All rights reserved.
//

import UIKit
import SwiftyJSON
import Alamofire


class CallParsingFunction: ParsingFunction {
    var blockStatus = Bool()
    
    public func deleteAccountService(onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void) {
        // Prepare params
        let requestDict = NSMutableDictionary.init()
        requestDict.setValue(UserDefaultModule.shared.getCurrentUserID(), forKey: "user_id")

        //make base method call
        self.ParsingFunctionCall(subURl: ACCOUNT_DELETE_API as NSString, params: requestDict as? Parameters, onSuccess:
            {response in
                success(response)
        }, onFailure: {errorResponse in
            failure(errorResponse)
        })
    }
    
    public func getUserProfileDetails(user_id:String, host_id: String, onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void) {
        // Prepare params
        let requestDict = NSMutableDictionary.init()
        if user_id != "" {
            requestDict.setValue(user_id, forKey: "user_id")
            requestDict.setValue(host_id, forKey: "host_id")
        }else{
            requestDict.setValue(host_id, forKey: "host_id")
        }
        
//        var requestDict = [String: Any]()
//        if user_id != "" {
//            print("CallParsingFunction UserId")
//            requestDict = ["user_id": user_id,"host_id": host_id]
//        } else {
//            print("CallParsingFunction")
//            requestDict = ["host_id": host_id]
//        }
        
        self.blockResponse = self.blockStatus
        
        //make base method call
        self.ParsingFunctionCall(subURl: Get_profile as NSString, params: requestDict as? Parameters, onSuccess: {response in
            success(response)
            print("successres",response)
        }, onFailure: {errorResponse in
            failure(errorResponse)
        })
    }
    
    public func editProfileData(user_id:String,full_name:String,last_name:String,gender:String,live_address:String,school:String,work:String,languages:String, onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void) {
        // Prepare params
        let requestDict = NSMutableDictionary.init()
        requestDict.setValue(user_id, forKey: "user_id")
        requestDict.setValue(full_name, forKey: "full_name")
        requestDict.setValue(last_name, forKey: "last_name")
        requestDict.setValue(gender, forKey: "gender")
        requestDict.setValue(live_address, forKey: "live_address")
        requestDict.setValue(school, forKey: "school")
        requestDict.setValue(work, forKey: "work")
        requestDict.setValue(languages, forKey: "languages")


        self.blockResponse = self.blockStatus
        
        //make base method call
        self.ParsingFunctionCall(subURl: Edit_profile as NSString, params: requestDict as? Parameters, onSuccess: {response in
            print(response)
            success(response)
        }, onFailure: {errorResponse in
            failure(errorResponse)
        })
    }

    public func editProfileData(param:Parameters?, onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void) {
        var requestDict = param
        requestDict?["user_id"] = UserDefaultModule().getCurrentUserID()! as String
        self.ParsingFunctionCall(subURl: Edit_profile as NSString, params: requestDict, onSuccess: {response in
            print(response)
            success(response)
        }, onFailure: {errorResponse in
            failure(errorResponse)
        })
    }
    public func editProfileImageData(param:Parameters?, onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void) {
        var requestDict = param
        requestDict?["user_id"] = UserDefaultModule().getCurrentUserID()! as String
        self.ParsingFunctionCall(subURl: API_CHANGE_USERIMAGE as NSString, params: requestDict, onSuccess: {response in
            success(response)
        }, onFailure: {errorResponse in
            failure(errorResponse)
        })
    }
    
    
    public func userLogin(email:String,password :String,onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void) {
        // Prepare params
        let requestDict = NSMutableDictionary.init()
        requestDict.setValue(email, forKey: "email")
        requestDict.setValue(password, forKey: "password")
        self.blockResponse = self.blockStatus
        
        //make base method call
        self.ParsingFunctionCall(subURl: Login_URL as NSString, params: requestDict as? Parameters, onSuccess:
            {
                response in
                success(response)
        }, onFailure: {errorResponse in
            failure(errorResponse)
        })
    }
    
    public func socialLogin(id: String, email: String, first_name: String, last_name: String, image_url: String, type: String, onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void){
        let requestDict = NSMutableDictionary.init()
        requestDict.setValue(id, forKey: "id")
        requestDict.setValue(email, forKey: "email")
        requestDict.setValue(first_name, forKey: "first_name")
        requestDict.setValue(last_name, forKey: "last_name")
        requestDict.setValue(image_url, forKey: "image_url")
        requestDict.setValue(type, forKey: "type")
        
        self.blockStatus = self.blockResponse
        
        self.ParsingFunctionCall(subURl: social_login_URL as NSString, params: requestDict as? Parameters, onSuccess: {response in
            print(response)
            success(response)
            
        }, onFailure: {errorResponse in
            print(errorResponse!)
            failure(errorResponse)
        })
    }
    public func MobileLogin(phone_no: String, onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void) {
        
        let requestDict = NSMutableDictionary.init()
        requestDict.setValue(phone_no, forKey: "phone_no")
        
        self.blockStatus = self.blockResponse
        
        self.ParsingFunctionCall(subURl: MOBILE_LOGIN_URL as NSString, params: requestDict as? Parameters, onSuccess: {response in
            print(response)
            success(response)
        }, onFailure: {errorResponse in
            print(errorResponse!)
            failure(errorResponse)
        })
    }
    
    public func getAdminDatas(onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void) {
        // Prepare params
        self.blockResponse = self.blockStatus
        
        //make base method call
        self.WithOutParamParsingFunctionCall(subURl: Get_admin_datas as NSString, onSuccess: {response in
            success(response)
        }, onFailure: {errorResponse in
            failure(errorResponse)
        })
    }
    
    
    public func getInviteFriendsData(user_id: String, email_id: String, onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void)
    {
        let requestDict = NSMutableDictionary.init()
        self.blockResponse = self.blockStatus
        requestDict.setValue(user_id, forKey: "user_id")
        requestDict.setValue(email_id, forKey: "email_id")
        
        self.ParsingFunctionCall(subURl: Invite_URL as NSString, params: (requestDict as! Parameters), onSuccess: { response in
            success(response)
        }, onFailure: {errorResponse in
            failure (errorResponse)
        })
    }
    
    public func getAdminData(onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void){
        self.blockResponse = self.blockStatus
        
        self.WithOutParamParsingFunctionCall(subURl: Admin_URL as NSString, onSuccess: {response in
            success(response)
        }, onFailure: {errorResponse in
            failure(errorResponse)
            
        })
    }
    
    public func ChangePassword(user_id: String, oldPassword: String, newPassword: String, onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void){
        let requestDict = NSMutableDictionary.init()
        
        requestDict.setValue(user_id, forKey: "user_id")
        requestDict.setValue(oldPassword, forKey: "old_password")
        requestDict.setValue(newPassword, forKey: "new_password")
        
        self.blockResponse = self.blockStatus
        
        self.ParsingFunctionCall(subURl: changePassword_URL as NSString, params: requestDict as? Parameters, onSuccess: { response in
            print(response)
            success(response)
        }, onFailure: { errorResponse in
            print(errorResponse ?? "Error")
            failure(errorResponse)
            })
    }

    public func setAddress(user_id: String, list_id: String, country_id: String, street_address: String, apt_address: String, city: String, state: String, zipcode: String, onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void){
        let requestDict = NSMutableDictionary.init()
        requestDict.setValue(user_id, forKey: "user_id")
        requestDict.setValue(list_id, forKey: "list_id")
        requestDict.setValue(country_id, forKey: "country_id")
        requestDict.setValue(street_address, forKey: "street_address")
        requestDict.setValue(apt_address, forKey: "apt_address")
        requestDict.setValue(city, forKey: "city")
        requestDict.setValue(state, forKey: "state")
        requestDict.setValue(zipcode, forKey: "zipcode")
        self.blockResponse = self.blockStatus
        
        self.ParsingFunctionCall(subURl: createListings_URL as NSString, params: requestDict as? Parameters, onSuccess: {response in
            print(response)
            success(response)
        }, onFailure: {errorResponse in
            failure(errorResponse)
        })
    }
    public func readReview(user_id: String, list_id: String, offset: String, limit: String, onSuccess success: @escaping ([ReviewStruct]) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void){
        let requestDict = NSMutableDictionary.init()
        requestDict.setValue(user_id, forKey: "user_id")
        requestDict.setValue(list_id, forKey: "list_id")
        requestDict.setValue(offset, forKey: "offset")
        requestDict.setValue(limit, forKey: "limit")
        self.blockResponse = self.blockStatus
        var reviewDataArray = [ReviewStruct]()
        self.ParsingFunctionCall(subURl: Read_Review_URL as NSString, params: requestDict as? Parameters, onSuccess: {response in
            if let status = response.value(forKey: "status") as? String  {
                if status != "false" {
                    let reviewArr = response.value(forKey: "review") as! [Any]
                    for review in reviewArr {
                        let reviewData = review as! NSDictionary
                        let reviewVal = ReviewStruct(list_id: "\(list_id)", list_name: "\(reviewData.value(forKey: "list_name") as? String ?? "")", reviewer_image: "\(reviewData.value(forKey: "reviewer_image")!)", review_date: "\(reviewData.value(forKey: "review_date")!)", review_rating: "\(reviewData.value(forKey: "review_rating")!)", reviewer_id: "\(reviewData.value(forKey: "reviewer_id")!)", reviewer_name: "\(reviewData.value(forKey: "reviewer_name")!)", reviewer_type: "\(reviewData.value(forKey: "reviewer_type") as? String ?? "")", user_review: "\(reviewData.value(forKey: "user_review")!)")
                        reviewDataArray.append(reviewVal)
                    }
                    success(reviewDataArray)
                }
                else {
                    success(reviewDataArray)
                }
            }        }, onFailure: {errorResponse in
            failure(errorResponse)
        })
    }
    public func readHostReview(user_id: String, offset: String, limit: String, onSuccess success: @escaping ([ReviewStruct]) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void){
        let requestDict = NSMutableDictionary.init()
        requestDict.setValue(user_id, forKey: "user_id")
        requestDict.setValue(offset, forKey: "offset")
        requestDict.setValue(limit, forKey: "limit")
        var reviewDataArray = [ReviewStruct]()
        self.blockResponse = self.blockStatus
        self.ParsingFunctionCall(subURl: Read_Host_Review_URL as NSString, params: requestDict as? Parameters, onSuccess: {response in
            if let status = response.value(forKey: "status") as? String  {
                if status != "false" {
                    let dict = response.value(forKey: "result") as! NSDictionary
                    let reviewArr = dict.value(forKey: "review") as! [Any]
                    for review in reviewArr {
                        let reviewData = review as! NSDictionary
                        let reviewVal = ReviewStruct(list_id: "\(reviewData.value(forKey: "list_id")!)", list_name: "\(reviewData.value(forKey: "list_name")!)", reviewer_image: "\(reviewData.value(forKey: "reviewer_image")!)", review_date: "\(reviewData.value(forKey: "review_date")!)", review_rating: "\(reviewData.value(forKey: "review_rating")!)", reviewer_id: "\(reviewData.value(forKey: "reviewer_id")!)", reviewer_name: "\(reviewData.value(forKey: "reviewer_name")!)", reviewer_type: "\(reviewData.value(forKey: "reviewer_type")!)", user_review: "\(reviewData.value(forKey: "user_review")!)")
                        reviewDataArray.append(reviewVal)
                    }
                    success(reviewDataArray)
                }
                else {
                    success(reviewDataArray)
                }
            }
        }, onFailure: {errorResponse in
            failure(errorResponse)
        })
    }
    public func signUp(params: NSMutableDictionary, onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void){
        self.blockResponse = self.blockStatus
        
        self.ParsingFunctionCall(subURl: Signup_URL as NSString, params: params as? Parameters, onSuccess: { response in
            print(response)
            success(response)
        }, onFailure: {errorResonse in
            failure(errorResonse)
        })
    }
    public func uploaduserDocument(params: NSMutableDictionary, onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void){
        self.blockResponse = self.blockStatus
        
        self.ParsingFunctionCall(subURl: UPLOAD_USER_DOCUMENT as NSString, params: params as? Parameters, onSuccess: { response in
            print(response)
            success(response)
        }, onFailure: {errorResonse in
            failure(errorResonse)
        })
    }
    public func forgotPassword(email: String, onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void){
        let requestDict = NSMutableDictionary.init()
        requestDict.setValue(email, forKey: "email")
        self.blockResponse = self.blockStatus
        
        self.ParsingFunctionCall(subURl: Forgot_Password_URL as NSString, params: requestDict as? Parameters, onSuccess: {response in
            print(response)
            success(response)
        }, onFailure: {errorResponse in
            failure(errorResponse)
        })
    }
    
    
    // Stripe Acc
    public func getStripeDetails(user_id:String, onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void) {
        // Prepare params
        let parameters: Parameters = ["user_id": user_id]
        self.blockResponse = self.blockStatus
        
        //make base method call
        self.postCall(subURl: API_GET_HOST_COUNTRY, params: parameters, onSuccess: {response in
            success(response)
        }, onFailure: {errorResponse in
            failure(errorResponse)
        })
    }
    public func getConversation(user_id: String, id: String, offset: String, limit: String, onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping(_ error: Error?) -> Void){
        let requestDict = NSMutableDictionary.init()
        requestDict.setValue(user_id, forKey: "user_id")
        requestDict.setValue(id, forKey: "id")
        requestDict.setValue(offset, forKey: "offset")
        requestDict.setValue(limit, forKey: "limit")
        self.blockResponse = self.blockStatus
        self.ParsingFunctionCall(subURl: get_Conversation_URL as NSString, params: requestDict as! Parameters, onSuccess: {response in
            print("response : \(response)")
            success(response)
        }, onFailure: {errorResponse in
            failure(errorResponse)
        })
    }

    public func uploadDoc(url: String, fileData:Data, uploaddoctype:String,fileName:String, type: String, onSuccess success: @escaping (NSDictionary) -> Void, onFailure failure: @escaping (String) -> Void) {

        let parameters = ["type":type]
        

        
        print("REQUEST : \(parameters)")
        print("data\(fileData)")
        
        AF.upload(multipartFormData: { (multipartFormData) in
            multipartFormData.append(fileData, withName: "audio", fileName:"audio.wav", mimeType: "voice/m4a")

            for (key, value) in parameters {
              multipartFormData.append((value.data(using: String.Encoding(rawValue: String.Encoding.utf8.rawValue))!), withName: key)
           }
        }, to: url, method:.post).responseData { response in
           switch response.result {
           case .success:
              do {
                 guard let data = response.data else {
                    print("Failure:: \(response.result)")
                    let alert = UIAlertController(title: "", message: Utility().language().value(forKey: "failed_upload_image") as? String ?? "failed_upload_image", preferredStyle: .alert)
                    let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
                    }
                    alert.addAction(action)
                    UIApplication.shared.keyWindow?.rootViewController?.present(alert, animated: true, completion: nil)
                    return
                 }
                 let jsonResponse = try JSONSerialization.jsonObject(with: data, options: []) as? [String:AnyObject]
                 success(jsonResponse! as NSDictionary)
              }
              catch {
                 print("Failure:: \(response.result)")
                 let alert = UIAlertController(title: "", message: Utility().language().value(forKey: "failed_upload_image") as? String ?? "failed_upload_image", preferredStyle: .alert)
                 let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
                 }
                 alert.addAction(action)
                 UIApplication.shared.keyWindow?.rootViewController?.present(alert, animated: true, completion: nil)
              }
              break
              
           case .failure(let error):
              let alert = UIAlertController(title: "", message: Utility().language().value(forKey: "failed_upload_image") as? String ?? "failed_upload_image", preferredStyle: .alert)
              let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
              }
              alert.addAction(action)
              UIApplication.shared.keyWindow?.rootViewController?.present(alert, animated: true, completion: nil)
           }
        }
    }
    public func postResCall(subURl: String, params: Parameters, encodingType: ParameterEncoding = URLEncoding.httpBody,  onSuccess success: @escaping (JSON) -> Void, onFailure failure: @escaping (_ error: Error?) -> Void){
        let BaseUrl = URL(string:subURl)
        print("BASE URL : \(subURl)")
        print("PARAMETER : \(params)")

        let headers : HTTPHeaders = [
            "Content-Type": "application/json",
            "X-Ios-Bundle-Identifier": (Bundle.main.bundleIdentifier ?? "")
        ]

        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        
        AF.request(BaseUrl!, method:.post, parameters: params, encoding: JSONEncoding.default, headers: headers).responseJSON { response in
            //sucesss block
            switch response.result {
            case .success(let value):
                let json = JSON(value)
                print("JSON: \(json)")
                if json["status"].boolValue == false {
                    
                }
                success(json)
            case .failure(let error):
                print(error)
//                debugPrint(String(data: response.data!, encoding: String.Encoding.utf8) ?? "")
                failure(error)
            }
            
        }
    }
}
