

import UIKit
import Cosmos

class ReviewCell: UITableViewCell {

    @IBOutlet weak var reviewTitleLabel: UILabel!
    @IBOutlet weak var wholeStackView: UIStackView!
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var reviewerNameLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    
    @IBOutlet weak var userDataStackView: UIStackView!
    @IBOutlet weak var reviewMessageLabel: UILabel!
    @IBOutlet weak var readallReviewButton: UIButton!
    @IBOutlet weak var reviewProfileButton: UIButton!
    @IBOutlet weak var ratingStackView: UIStackView!
    @IBOutlet weak var RatingView: CosmosView!
    @IBOutlet weak var LineView: UIView!
    
    var isUser_Verified = String()
    var profileDataDict = NSMutableDictionary()
    let getsearchData = CallParsingFunction()
    override func awakeFromNib() {
        super.awakeFromNib()
        self.userDataStackView.isUserInteractionEnabled = true
        self.reviewTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular17, align: .left, text: "reviews")
        self.reviewerNameLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "")
        self.dateLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "mail_address")
        self.reviewMessageLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "phone_no")
        self.reviewMessageLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "phone_no")
        self.readallReviewButton.config(color: UIColor(named: "AppColor") ?? .white, font: regular14, align: .left, title: "read_all")
        self.profileImageView.layer.cornerRadius = self.profileImageView.frame.height / 2
        self.profileImageView.clipsToBounds = true
        // Initialization code
    }
    
    func loadHostReviewData(_ reviewData: ReviewStruct) {
        // UI Changes
        self.wholeStackView.removeArrangedSubview(reviewTitleLabel)
        self.wholeStackView.spacing = 5
        self.ratingStackView.removeArrangedSubview(RatingView)
        self.userDataStackView.insertArrangedSubview(RatingView, at: 2)
        self.userDataStackView.alignment = .center
        self.ratingStackView.isHidden = true
        self.LineView.isHidden = false
        self.wholeStackView.insertArrangedSubview(reviewTitleLabel, at: 2)
        self.reviewTitleLabel.config(color: UIColor(named: "AppColor") ?? .white, font: regular14, align: .left, text: "read_all")
        let userId = (UserDefaultModule().getCurrentUserID() ?? "") as String
        getsearchData.getUserProfileDetails(user_id: userId, host_id: reviewData.reviewer_id) { response in
            if let data = response.object(forKey: "result") as? [AnyHashable : Any]{
                self.profileDataDict.removeAllObjects()
                self.profileDataDict.addEntries(from: data)
                if let verified_ = self.profileDataDict.object(forKey: "profile_verified") as? String{
                    self.isUser_Verified = verified_
                    print("isUser_Verified",self.isUser_Verified)
                    self.reviewerNameLabel.setImageWithLabel(self.isUser_Verified, userName: reviewData.reviewer_name)
                }
            }
        } onFailure: { error in
            print("Verified Data get error : \(error?.localizedDescription ?? "")")
        }
//        self.reviewerNameLabel.text = reviewData.reviewer_name
        let  reviewDate = "\(Utility().unixTimeStamptoDate(timeStamp:String(format:"%f", (Double(reviewData.review_date) ?? Double(0)))))"
        self.dateLabel.text = reviewDate
        
        self.reviewMessageLabel.text = reviewData.user_review
        self.RatingView.rating = Double(reviewData.review_rating) ?? Double(0)
        self.profileImageView.sd_setImage(with: URL(string: reviewData.reviewer_image), placeholderImage:#imageLiteral(resourceName: "placeholder"))
        print("reviewTitleLabel:\(reviewData.list_name)")
        self.reviewTitleLabel.text = reviewData.list_name
    }
    func loadData(_ reviewData: ReviewModel, result: viewDetailsResut) {
        let userId = (UserDefaultModule().getCurrentUserID() ?? "") as String
        getsearchData.getUserProfileDetails(user_id: userId, host_id: "\(reviewData.reviewerId ?? 0)") { response in
            if let data = response.object(forKey: "result") as? [AnyHashable : Any]{
                self.profileDataDict.removeAllObjects()
                self.profileDataDict.addEntries(from: data)
                if let verified_ = self.profileDataDict.object(forKey: "profile_verified") as? String{
                    self.isUser_Verified = verified_
                    print("isUser_Verified",self.isUser_Verified)
                    self.reviewerNameLabel.setImageWithLabel(self.isUser_Verified, userName: reviewData.reviewerName)
                }
            }
        } onFailure: { error in
            print("Verified Data get error : \(error?.localizedDescription ?? "")")
        }
//        self.reviewerNameLabel.text = reviewData.reviewerName
        let  reviewDate = "\(Utility().unixTimeStamptoDate(timeStamp:String(format:"%f", (Double(reviewData.reviewDate)))))"
        self.dateLabel.text = reviewDate
        
        
        var reviewCount = ""
        if Int(result.totalReviews) ?? 0 <= 1{
            reviewCount = (Utility().language().value(forKey: "read_all") as? String ?? "") + " \(result.totalReviews ?? "") " + " \(Utility().language().value(forKey: "review") as? String ?? "")"
        }else{
            reviewCount = (Utility().language().value(forKey: "read_all") as? String ?? "") + " \(result.totalReviews ?? "") " + " \(Utility().language().value(forKey: "reviews_small") as? String ?? "")"
        }
        
        self.reviewMessageLabel.text = reviewData.userReview
        self.readallReviewButton.setTitle(reviewCount, for: .normal)
        self.RatingView.rating = Double(result.averageRating) ?? Double(0)
        let imageName : String = reviewData.reviewerImage
        self.profileImageView.sd_setImage(with: URL(string: imageName), placeholderImage:#imageLiteral(resourceName: "placeholder"))
    }
    func configData(_ profileDataDict: NSMutableDictionary) {
        if let reviewData = profileDataDict.value(forKey: "review") as? NSDictionary {
          
            let userId = (UserDefaultModule().getCurrentUserID() ?? "") as String
          let reviewer_id = reviewData.value(forKey: "reviewer_id") as? String ?? ""
            getsearchData.getUserProfileDetails(user_id: userId, host_id: reviewer_id) { response in
                if let data = response.object(forKey: "result") as? [AnyHashable : Any]{
                    self.profileDataDict.removeAllObjects()
                    self.profileDataDict.addEntries(from: data)
                    if let verified_ = self.profileDataDict.object(forKey: "profile_verified") as? String{
                        self.isUser_Verified = verified_
                        let reviewer_name = reviewData.value(forKey: "reviewer_name") as? String ?? ""
                        self.reviewerNameLabel.setImageWithLabel(self.isUser_Verified, userName: reviewer_name)
                    }
                }
            } onFailure: { error in
                print("Verified Data get error : \(error?.localizedDescription ?? "")")
            }
           
           
            var startunixtimeStamp = NSNumber()
            startunixtimeStamp = (reviewData.value(forKey: "review_date") as? NSNumber)!
            let  reviewDate = "\(Utility().unixTimeStamptoDate(timeStamp:String(format:"%f", startunixtimeStamp.doubleValue)))"
            self.dateLabel.text = reviewDate

            var reviewCount = ""
            if Int("\(profileDataDict.value(forKey: "total_reviews") as? Int ?? 0)") ?? 0 <= 1{
                
                reviewCount = (Utility().language().value(forKey: "read_all") as? String ?? "") + " \(profileDataDict.value(forKey: "total_reviews") as? Int ?? 0)" + " \(Utility().language().value(forKey: "review") as? String ?? "")"
                print("comehere:\(reviewCount)")
            }else{
                reviewCount = (Utility().language().value(forKey: "read_all") as? String ?? "") + " \(profileDataDict.value(forKey: "total_reviews") as? Int ?? 0)" + " \(Utility().language().value(forKey: "reviews_small") as? String ?? "")"
                print("comehere1:\(reviewCount)")
            }
            
            self.reviewMessageLabel.text = reviewData.value(forKey: "user_review") as? String ?? ""
            self.readallReviewButton.setTitle(reviewCount, for: .normal)
            self.RatingView.rating = (profileDataDict.value(forKey: "average_rating") as? Double ?? Double(0))
            let imageName : String = reviewData.object(forKey: "reviewer_image") as! String
            self.profileImageView.sd_setImage(with: URL(string: imageName), placeholderImage:#imageLiteral(resourceName: "placeholder"))

        }
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
