

import Foundation
import UIKit

class ListViewModel {
    
    var viewModel: viewListingModel?
    var collectionListModel: ListcollectionModel?
    var timeZone: TimeZoneRsult?
    
    public func createList(status: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = CreateListModel.shared.initialCreateList(status: status)
    
        ParsingFunction().postDataCall(subURl: createListings_URL, params: parameter, onSuccess: { (result) in
            let rootclass = viewListingModel.init(fromJson: result)
            self.viewModel = rootclass
            print(result)
            if !rootclass.status && rootclass.message == "Your account has been blocked . please contact Ampersand: Rent & Share at support@ampersandph.com to unblock"{
                self.hostBlockAlert()
            }
            else {
                success("Success")
            }
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
    func hostBlockAlert() {
        let appDelegate = UIApplication.shared.delegate as! AppDelegate

        let alertController = UIAlertController(title: "Ampersand: Rent & Share", message: (Utility().language().value(forKey: "Your account has been blocked . please contact Ampersand: Rent & Share at support@ampersandph.com to unblock") as? String ?? "Your account has been blocked . please contact Ampersand: Rent & Share at support@ampersandph.com to unblock"), preferredStyle: .alert)
        
        let okAction = UIAlertAction(title: "OK", style: UIAlertAction.Style.default) {
            UIAlertAction in
            NSLog("OK Pressed")
            
            appDelegate.settingRootViewControllerFunction(0)
        }
        
        alertController.addAction(okAction)
        appDelegate.window?.rootViewController?.present(alertController, animated: true, completion: nil)
    }
    public func viewList(user_id: String,offset: String, limit: String , onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = ["user_id":user_id, "offset":offset, "limit":limit]
    
        ParsingFunction().postDataCall(subURl: MyListingURL, params: parameter, onSuccess: { (result) in
            let rootclass = ListcollectionModel.init(fromJson: result)
            self.collectionListModel = rootclass
            
            print(result)
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
    public func createListData(param: Parameters, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = param
    
        ParsingFunction().postDataCall(subURl: createListings_URL, params: parameter, onSuccess: { (result) in
            let rootclass = viewListingModel.init(fromJson: result)
            self.viewModel = rootclass
            print(result)
            if !rootclass.status && rootclass.message == "Your account has been blocked . please contact Ampersand: Rent & Share at support@ampersandph.com to unblock"{
                self.hostBlockAlert()
            }
            else {
                success("Success")
            }
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
    public func basePriceData(currency_code: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = ["currency_code":currency_code]
    
        ParsingFunction().postDataCall(subURl: API_BASE_PRICE, params: parameter, onSuccess: { (result) in
            if result["status"].boolValue == true {
                success(result["price"].stringValue)
            }
            else {
                success("Success")
            }
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
    public func GetTimeZoneForCountry(country_code: String, user_id: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = ["country_code":country_code,"user_id": user_id]
    
        ParsingFunction().postDataCall(subURl: API_TIME_ZONE, params: parameter, onSuccess: { (result) in
            let rootclass = TimeZoneRsult.init(fromJson: result)
            self.timeZone = rootclass
            print(result)
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
}
