//
//  UploadServices.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 23/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import Foundation
import Alamofire

class UploadServices {
    //MARK: upload profiel pic service
   public func uploadProfilePic(profileimage:Data,user_id:String,type: String,imagecount: String,documentType:String, onSuccess success: @escaping (NSDictionary) -> Void) {
      let BaseUrl = URL(string: ImageURL)
      var parameters = ["user_id":user_id,"type":type,"sitename":webURL]
      if type == "listing" {
         parameters["imagecount"] = imagecount
      }
      var mimetype = ""
      var filename = ""
      if documentType == "document" {
         mimetype = "application/pdf"
         filename = "profilepic.pdf"
      }else {
         mimetype = "image/jpeg"
         filename = "profilepic.jpeg"
      }
      print("BaseURL: \(BaseUrl)")
      print("Parameters: \(parameters)")
      AF.upload(multipartFormData: { (multipartFormData) in
         multipartFormData.append(profileimage, withName: "images", fileName: filename, mimeType: mimetype)
         for (key, value) in parameters {
            multipartFormData.append((value.data(using: String.Encoding(rawValue: String.Encoding.utf8.rawValue))!), withName: key)
         }
      }, to: BaseUrl!, method:.post).responseData { response in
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
    public func uploadListPic(profileData:[Data],user_id:String,type: String,imagecount: String, onSuccess success: @escaping (NSDictionary) -> Void) {
        let BaseUrl = URL(string: ImageURL)
        var parameters = ["user_id":user_id,"type":type,"sitename":webURL]
       print("baseurl: \(BaseUrl)")
       print("parameter \(parameters)")
        if type == "listing" {
            parameters["imagecount"] = imagecount
        }
       print("parameter \(parameters)")
       AF.upload(multipartFormData: { (multipartFormData) in
          for imageData in profileData {
              multipartFormData.append(imageData, withName: "images", fileName: "profilepic.jpeg", mimeType: "image/jpeg")
          }
          for (key, value) in parameters {
              multipartFormData.append((value.data(using: String.Encoding(rawValue: String.Encoding.utf8.rawValue))!), withName: key)
          }
      }, to: BaseUrl!, method:.post).responseData { response in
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
    public func uploadStripePic(profileimage:Data,doctype: String, user_id:String,type: String, onSuccess success: @escaping (NSDictionary) -> Void) {
        let BaseUrl = URL(string: ImageURL)
        let parameters = ["user_id":user_id,"type":type,"sitename":webURL, "doctype":doctype]

       AF.upload(multipartFormData: { (multipartFormData) in
          multipartFormData.append(profileimage, withName: "images", fileName: "profilepic.jpg", mimeType: "image/jpg")
          for (key, value) in parameters {
              multipartFormData.append((value.data(using: String.Encoding(rawValue: String.Encoding.utf8.rawValue))!), withName: key)
          }
      }, to: BaseUrl!, method:.post).responseData { response in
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
}
extension UIImage {
    func resized(withPercentage percentage: CGFloat, isOpaque: Bool = true) -> UIImage? {
        let canvas = CGSize(width: size.width * percentage, height: size.height * percentage)
        let format = imageRendererFormat
        format.opaque = isOpaque
        return UIGraphicsImageRenderer(size: canvas, format: format).image {
            _ in draw(in: CGRect(origin: .zero, size: canvas))
        }
    }
    func resized(toWidth width: CGFloat, isOpaque: Bool = true) -> UIImage? {
        let canvas = CGSize(width: width, height: CGFloat(ceil(width/size.width * size.height)))
        let format = imageRendererFormat
        format.opaque = isOpaque
        return UIGraphicsImageRenderer(size: canvas, format: format).image {
            _ in draw(in: CGRect(origin: .zero, size: canvas))
        }
    }
}
