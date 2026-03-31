
import Foundation

class viewDetailsViewModel {
    
    var detailsModel: ViewDetailsModel?

    public func viewList(user_id: String,list_id: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        var parameter = [String: Any]()
        if user_id != ""{
        parameter = ["user_id":user_id, "list_id":list_id]
        } else {
            parameter = ["list_id":list_id]
        }
        ParsingFunction().postDataCall(subURl: ListDetails_URL, params: parameter, onSuccess: { (result) in
            let rootclass = ViewDetailsModel.init(fromJson: result)
            self.detailsModel = rootclass
            print(result)
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
    public func addOrRemoveWishList(user_id: String,list_id: String,wish_id: String, onSuccess success: @escaping (String) -> Void, onFailure failure: @escaping (String) -> Void){
        
        let parameter: [String: Any] = ["user_id":user_id, "list_id":list_id, "wish_id":wish_id]
    
        ParsingFunction().postDataCall(subURl: CreateWishList_URL, params: parameter, onSuccess: { (result) in
            let rootclass = ViewDetailsModel.init(fromJson: result)
            self.detailsModel = rootclass
            
            print(result)
            success("Success")
            
        }) { (error) in
            print(error?.localizedDescription ?? "")
            failure(error?.localizedDescription ?? "")
        }
    }
}
