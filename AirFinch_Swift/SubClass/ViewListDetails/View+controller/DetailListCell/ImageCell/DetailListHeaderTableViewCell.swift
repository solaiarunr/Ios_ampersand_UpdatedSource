//
//  DetailListHeaderTableViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 04/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
//solaipandi
class DetailListHeaderTableViewCell: UITableViewCell {

    @IBOutlet weak var deviderView: UIView!
    @IBOutlet weak var aboutLabelHeightConst: NSLayoutConstraint!
    @IBOutlet weak var aboutDescLabel: UILabel!
    @IBOutlet weak var aboutTitleLabel: UILabel!
    @IBOutlet weak var aboutStackView: UIStackView!
    @IBOutlet weak var productStackView: UIStackView!
    @IBOutlet weak var listDetailsTwoStackView: UIStackView!
    @IBOutlet weak var listDetailStackView: UIStackView!
    @IBOutlet weak var AlllistDetailStackView: UIStackView!
    
    @IBOutlet weak var listTitleLabel: UILabel!
    @IBOutlet weak var listDetailLabel: UILabel!
    @IBOutlet weak var categoryimage: UIImageView!
    @IBOutlet weak var hostNameLabel: UILabel!
    @IBOutlet weak var hostImageButton: UIButton!
    
    @IBOutlet weak var descButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    
    @IBOutlet weak var securityDepButton: UIButton!
    @IBOutlet weak var securiyDepLabel: UILabel!
    @IBOutlet weak var securiyDepStackView: UIStackView!
    
    @IBOutlet weak var miniRentPriceButton: UIButton!
    @IBOutlet weak var miniRentPriceLabel: UILabel!
    @IBOutlet weak var miniRentPriceStackView: UIStackView!
    
    @IBOutlet weak var readMoreButton: UIButton!
    @IBOutlet weak var productLabel: UILabel!
    @IBOutlet weak var productButton: UIButton!
    
    @IBOutlet weak var dotView: UIView!
    @IBOutlet weak var dottedView: UIView!
    
    @IBOutlet weak var line1View: UIView!
    @IBOutlet weak var line2View: UIView!
    
    @IBOutlet weak var bookedDateLbl: UILabel!
    
    let appDelegate = UIApplication.shared.delegate as! AppDelegate
    var valueTemp = false
    
    var calendar: Calendar {
        return Utility.calendar
    }
    
    var rental_fee: String = ""{
        didSet{
            titleLabel.text = "rental_fee".localized + " x \(rental_fee)"
        }
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.dottedView.cornerViewRadius()
        self.categoryimage.contentMode = .scaleAspectFill
        self.listTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: titleFont, align: .left, text: "")
        self.listDetailLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regular17, align: .left, text: "")
        self.hostNameLabel.config(color: UIColor(named: "secondary_text") ?? .white, font: regularFont, align: .left, text: "")
        self.bookedDateLbl.config(color: UIColor(named: "secondary_text") ?? .white, font: regularFont, align: .left, text: "")
        self.aboutTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular17, align: .left, text: "about_listing")
        self.aboutDescLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regular14, align: .left, text: "about_listing")

        self.titleLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regular17, align: .left, text: "")
        self.securiyDepLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regular17, align: .left, text: "")
        self.miniRentPriceLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regular17, align: .left, text: "")
        self.productLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "protect_payment_description")
        self.descButton.config(color: UIColor(named: "primary_text") ?? .white, font: regular17, align: .trailing, title: "")
        self.securityDepButton.config(color: UIColor(named: "primary_text") ?? .white, font: regular17, align: .trailing, title: "")
        self.miniRentPriceButton.config(color: UIColor(named: "primary_text") ?? .white, font: regular17, align: .trailing, title: "")
        self.readMoreButton.config(color: UIColor(named: "accent") ?? .white, font: regular17, align: .left, title: "read_more")
        self.hostImageButton.cornerRoundRadius()
        self.productButton.setImage(#imageLiteral(resourceName: "shield"), for: .normal)
        self.hostImageButton.imageView?.contentMode = .scaleAspectFill
        self.bookedDateLbl.isHidden = true
        self.securiyDepStackView.isHidden = true
        self.miniRentPriceStackView.isHidden = true
        self.line1View.isHidden = true
        self.line2View.isHidden = true
    }

    func loadData(result: viewDetailsResut, index: Int,is_Verified: String) {
        self.descButton.setTitleColor(UIColor(named: "primary_text") ?? .white, for: .normal)
        self.listTitleLabel.isUserInteractionEnabled = false
        self.line1View.isHidden = true
        self.line2View.isHidden = true
        if index == 16 {
            self.deviderView.isHidden = false
            self.separatorInset = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
            self.productStackView.isHidden = false
            self.listDetailStackView.isHidden = true
            self.listDetailsTwoStackView.isHidden = true
            self.aboutStackView.isHidden = true
            self.securiyDepStackView.isHidden = true
            self.miniRentPriceStackView.isHidden = true
        }
        else if index == 0 {
            self.deviderView.isHidden = false
            self.productStackView.isHidden = true
            self.listDetailStackView.isHidden = false
            self.listDetailsTwoStackView.isHidden = true
            self.aboutStackView.isHidden = true
            self.securiyDepStackView.isHidden = true
            self.miniRentPriceStackView.isHidden = true
            self.listTitleLabel.text = result.listName
            self.listDetailLabel.textColor = UIColor(named: "TitleColor") ?? .white
            //self.listDetailLabel.text = "\(result.category_name ?? "")"
            
//            let url = URL(string:"\(result.category_image ?? "")")
//            if let data = try? Data(contentsOf: url!){
//                imageAttachment.image = UIImage(data: data)
//            }
            
            setCategoryWithIcon(result.category_name, data: nil)
            getImageWithData(result.category_image) { data in
                if let imageData = data{
                    self.setCategoryWithIcon(result.category_name, data: imageData)
                }
            }
        
            let hostString = (Utility().language().value(forKey: "hosted_by") as? String ?? "") + " " + result.hostName
            self.categoryimage.sd_setImage(with: URL(string: "\(result.category_image ?? "")")) { (image, error, cache, url) in
                if error != nil {
                    print("error.banner:\(error?.localizedDescription ?? "")")
                   
                }
            }
            /*let myAttribute = [ NSAttributedString.Key.foregroundColor: UIColor(named: "accent") ?? .white]

                let underlineAttriString = NSMutableAttributedString(string: hostString)
            let text = hostString as NSString
            let range1 = text.range(of: result.hostName)
            underlineAttriString.addAttributes(myAttribute as [NSAttributedString.Key : Any], range: range1)
            self.hostNameLabel.attributedText = underlineAttriString*/
            
            self.hostNameLabel.setImageWithLabel(is_Verified, userName: result.hostName,isDetailList: true,isListBy: true)
            
            self.hostImageButton.sd_setImage(with: URL(string: result.hostImage), for: .normal, placeholderImage: #imageLiteral(resourceName: "placeholder"), completed: nil)
        }
        else if index == 2 {
            self.productStackView.isHidden = true
            self.listDetailStackView.isHidden = true
            self.listDetailsTwoStackView.isHidden = true
            self.aboutStackView.isHidden = false
            self.securiyDepStackView.isHidden = true
            self.miniRentPriceStackView.isHidden = true
            self.aboutDescLabel.text = result.descriptionField
            let descriptionLines = self.calculateMaxLines(text: result.descriptionField)
            print("descriptionLines : \(descriptionLines)")
            if descriptionLines <= 6 {
                self.aboutLabelHeightConst.priority = .defaultLow
                self.readMoreButton.isHidden = true
                self.aboutDescLabel.numberOfLines = 0
            }else {
                /*
                if self.readMoreButton.tag != 1 {
                    self.aboutLabelHeightConst.priority = .defaultHigh
                    self.aboutDescLabel.numberOfLines = 2
                }
                else {
                    self.aboutLabelHeightConst.priority = .defaultLow
                    self.aboutDescLabel.numberOfLines = 0
                }
                self.readMoreButton.isHidden = false
                */
                if self.valueTemp == false {
                    self.aboutLabelHeightConst.priority = .defaultLow
                    self.aboutDescLabel.numberOfLines = 6
                }else {
                    self.aboutLabelHeightConst.priority = .defaultLow
                    self.aboutDescLabel.numberOfLines = 0
                }
                self.readMoreButton.isHidden = false
            }
        }
        else {
            self.productStackView.isHidden = true
            self.listDetailStackView.isHidden = true
            self.listDetailsTwoStackView.isHidden = false
            self.aboutStackView.isHidden = true

            if index == 3 {
                if result.minimumStay == 0 || result.durationType == "perhour"{
                    self.isHidden = true
                }
                else {
                    self.isHidden = false
                }
                self.titleLabel.text = (Utility().language().value(forKey: "minimumstay") as? String ?? "")
                var desc = ""
                if result.minimumStay == 1 {
                    desc = "\(result.minimumStay ?? 0) " + (Utility().language().value(forKey: "hour") as? String ?? "")
                }
                else {
                    desc = "\(result.minimumStay ?? 0) " + (Utility().language().value(forKey: "hours") as? String ?? "")
                }
                self.descButton.setTitle(desc, for: .normal)
                let securityDeposit = Double(result.securityDeposit) ?? 0.0
                let minimum_rent_price = result.minimum_rental ?? 0.0
                let admin_minimum_rent_price = result.admin_minimum_rental_price ?? 0.0
                
                self.securiyDepStackView.isHidden = securityDeposit < 1
                self.miniRentPriceStackView.isHidden = minimum_rent_price < 1 ? admin_minimum_rent_price < 1 : false
                self.securiyDepLabel.text = "refund_security".localized
                self.miniRentPriceLabel.text = "minimum_rental_price".localized
                self.securityDepButton.setTitle("\(result.currency ?? "") \(securityDeposit.removeZerosFromEnd())", for: .normal)
                let minimum_rent = minimum_rent_price < 1 ? admin_minimum_rent_price : minimum_rent_price
                self.miniRentPriceButton.setTitle("\(result.currency ?? "") \(minimum_rent.removeZerosFromEnd())", for: .normal)
                self.line1View.isHidden = false
                self.line2View.isHidden = securityDeposit < 1
            }
            else if index == 4 {
                if result.maximumStay == 0 || result.durationType == "perhour"{
                    self.isHidden = true
                }
                else {
                    self.isHidden = false
                }
                self.titleLabel.text = (Utility().language().value(forKey: "maximumstay") as? String ?? "")
                var desc = ""
                if result.maximumStay == 1 {
                    desc = "\(result.maximumStay ?? 0) " + (Utility().language().value(forKey: "night") as? String ?? "")
                }
                else {
                    desc = "\(result.maximumStay ?? 0) " + (Utility().language().value(forKey: "nights") as? String ?? "")
                    print("MaximumStay ==> \(result.maximumStay ?? 0)")
                }
                self.descButton.setTitle(desc, for: .normal)
            }
            else if index == 7 || index == 8{
                let nightTime = result.nightAvailabletime.components(separatedBy: "-")
                var desc = ""
                if index == 7 {
                    self.titleLabel.text = (Utility().language().value(forKey: "check-in") as? String ?? "")
                    desc = "\(nightTime.first ?? "")"
                }
                else {
                    self.titleLabel.text = (Utility().language().value(forKey: "check-out") as? String ?? "")
                    desc = "\(nightTime.last ?? "")"
                }
                self.descButton.setTitle(desc, for: .normal)
                self.securiyDepStackView.isHidden = true
                self.miniRentPriceStackView.isHidden = true
            }
            else if index == 10 {
                self.titleLabel.text = (Utility().language().value(forKey: "house_rules") as? String ?? "")
                self.descButton.setTitleColor(UIColor(named: "accent") ?? .white, for: .normal)
               // self.descButton.setTitle((Utility().language().value(forKey: "view") as? String ?? ""), for: .normal)
                self.descButton.setTitle((Utility().language().value(forKey: "see") as? String ?? ""), for: .normal)
                self.securiyDepStackView.isHidden = true
                self.miniRentPriceStackView.isHidden = true
            }
            else if index == 12 {
                self.titleLabel.text = (Utility().language().value(forKey: "cancellation") as? String ?? "")
                self.descButton.setTitle(result.cancellationType, for: .normal)
                self.descButton.setTitleColor(UIColor(named: "accent") ?? .white, for: .normal)
                self.securiyDepStackView.isHidden = true
                self.miniRentPriceStackView.isHidden = true
                self.deviderView.isHidden = false
                self.separatorInset = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
                //self.line2View.isHidden = false
            }
            else if index == 13 {
                self.titleLabel.text = (Utility().language().value(forKey: "availability") as? String ?? "")
                self.descButton.setTitleColor(UIColor(named: "accent") ?? .white, for: .normal)
                
                self.descButton.setTitle((Utility().language().value(forKey: "check") as? String ?? ""), for: .normal)
                self.securiyDepStackView.isHidden = true
                self.miniRentPriceStackView.isHidden = true
                self.deviderView.isHidden = false
                self.separatorInset = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
            }
            else if index == 14 {
                self.titleLabel.text = (Utility().language().value(forKey: "amenities") as? String ?? "")
                self.descButton.setTitle((Utility().language().value(forKey: "see") as? String ?? ""), for: .normal)
                self.descButton.setTitleColor(UIColor(named: "accent") ?? .white, for: .normal)
                self.securiyDepStackView.isHidden = true
                self.miniRentPriceStackView.isHidden = true

            }
            else if index == 15 {
                self.titleLabel.text = (Utility().language().value(forKey: "contact host") as? String ?? "")
                self.descButton.setTitle((Utility().language().value(forKey: "message") as? String ?? ""), for: .normal)
                self.descButton.setTitleColor(UIColor(named: "accent") ?? .white, for: .normal)
                self.securiyDepStackView.isHidden = true
                self.miniRentPriceStackView.isHidden = true
                self.deviderView.isHidden = false
                self.separatorInset = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)

            }
            else if index == 17 {
                
                self.titleLabel.text = (Utility().language().value(forKey: "report_list") as? String ?? "")
                if result.reportId != "" {
                    self.descButton.setTitle((Utility().language().value(forKey: "undo") as? String ?? "undo"), for: .normal)
                    self.deviderView.isHidden = false
                    self.separatorInset = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
                }
                else {
                    self.descButton.setTitle((Utility().language().value(forKey: "report") as? String ?? ""), for: .normal)
                    self.deviderView.isHidden = false
                    self.separatorInset = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
                }
                self.descButton.setTitleColor(UIColor(named: "accent") ?? .white, for: .normal)
                self.securiyDepStackView.isHidden = true
                self.miniRentPriceStackView.isHidden = true
                self.deviderView.isHidden = false
                self.separatorInset = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
            }
        }
    }
    func loadDetailSubDatas(title: String, image: String, isImageVisible: Bool) {
        self.productStackView.isHidden = false
        self.listDetailStackView.isHidden = true
        self.listDetailsTwoStackView.isHidden = true
        self.aboutStackView.isHidden = true
        self.AlllistDetailStackView.isHidden = true
        self.deviderView.isHidden = false
        self.separatorInset = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
        self.productLabel.text = title
        if isImageVisible {
            self.productButton.isHidden = true
            self.productButton.sd_setImage(with: URL(string: image), for: .normal, placeholderImage: #imageLiteral(resourceName: "bath"), completed: nil)
        }
        else {
            self.productButton.isHidden = true
        }
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    func calculateMaxLines(text: String) -> Int {
        let maxSize = CGSize(width: frame.size.width, height: CGFloat(Float.infinity))
        let charSize = regular14!.lineHeight
        let text = (text) as NSString
        let textSize = text.boundingRect(with: maxSize, options: .usesLineFragmentOrigin, attributes: [NSAttributedString.Key.font: regular14!], context: nil)
        let linesRoundedUp = Int(ceil(textSize.height/charSize))
        return linesRoundedUp
    }
    
    
    func loadPayAndReviewView(result: PayResult, index: Int, type: String,is_Verified: String) {
        self.listTitleLabel.isUserInteractionEnabled = false
        self.line1View.isHidden = true
        self.line2View.isHidden = true
        if index == 0 {
            self.deviderView.isHidden = true
            self.bookedDateLbl.text = "dkbvckavjkcachkjash cjads"
            self.productStackView.isHidden = true
            self.listDetailStackView.isHidden = false
            self.line1View.isHidden = false
            self.listDetailsTwoStackView.isHidden = true
            self.listTitleLabel.isUserInteractionEnabled = true
            self.aboutStackView.isHidden = true
            self.listTitleLabel.isHidden = false
            self.listTitleLabel.text = result.listName ?? ""
            self.categoryimage.sd_setImage(with: URL(string: "\(result.category_image ?? "")")) { (image, error, cache, url) in
                if error != nil {
                    print("error.banner:\(error?.localizedDescription ?? "")")
                   
                }
            }
            self.listDetailLabel.textColor = UIColor(named: "TitleColor") ?? .white
            //self.listDetailLabel.text = result.category_name
            
//            let url = URL(string:"\(result.category_image ?? "")")
//            if let data = try? Data(contentsOf: url!){
//                imageAttachment.image = UIImage(data: data)
//            }
            
            setCategoryWithIcon(result.category_name, data: nil)
            getImageWithData(result.category_image) { data in
                if let imageData = data{
                    self.setCategoryWithIcon(result.category_name, data: imageData)
                }
            }
            
            
            if result.date != nil && result.date != ""{
                self.bookedDateLbl.isHidden = false
                self.bookedDateLbl.text = "\(Utility().language().value(forKey: "booked_on") as? String ?? "")\(" ")\(Utility().timeStampWithDateFormat(timeStamp: "\(result.date ?? "18 Aug 12.30 PM")", dateFormat: "dd MMM hh:mm aa"))"
            }else{
                self.bookedDateLbl.isHidden = true
            }

            
            var hostString = (Utility().language().value(forKey: "booked_by") as? String ?? "") + " " + result.guestName
            var userName = result.guestName
            if "\(result.hostId ?? "")" == "\((UserDefaultModule().getCurrentUserID()!))" {
                hostString = (Utility().language().value(forKey: "booked_by") as? String ?? "") + " " + result.guestName
                self.hostImageButton.sd_setImage(with: URL(string: result.guestImage), for: .normal, placeholderImage: #imageLiteral(resourceName: "placeholder"), completed: nil)
                userName = result.guestName
                let paragraphStyle = NSMutableParagraphStyle()
                paragraphStyle.baseWritingDirection = NSParagraphStyle.defaultWritingDirection(forLanguage: "ar")

                let myAttribute = [ NSAttributedString.Key.foregroundColor: UIColor(named: "accent") ?? .white, NSAttributedString.Key.paragraphStyle:paragraphStyle]

                    let underlineAttriString = NSMutableAttributedString(string: hostString)
                let text = hostString as NSString
                let range1 = text.range(of: userName ?? "")
                underlineAttriString.addAttributes(myAttribute as [NSAttributedString.Key : Any], range: range1)
//                    self.hostNameLabel.attributedText = underlineAttriString
                self.hostNameLabel.setImageWithLabel11(is_Verified, userName: result.guestName,isDetailList: true,isListBy: true)
            } else {
                hostString = (Utility().language().value(forKey: "hosted_by") as? String ?? "") + " " + result.hostName
                userName = result.hostName
                self.hostImageButton.sd_setImage(with: URL(string: result.hostImage), for: .normal, placeholderImage: #imageLiteral(resourceName: "placeholder"), completed: nil)
                self.hostNameLabel.setImageWithLabel(is_Verified, userName: result.hostName,isDetailList: true,isListBy: true)
            }
           
//            self.hostNameLabel.setImageWithLabel(is_Verified, userName: result.hostName,isDetailList: true,isListBy: true)

        }
        else if index == 1 || index == 2 {
            self.productStackView.isHidden = true
            self.listDetailStackView.isHidden = true
            self.listDetailsTwoStackView.isHidden = false
            self.aboutStackView.isHidden = true
            self.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "")
            self.descButton.config(color: UIColor(named: "primary_text") ?? .white, font: regularFont, align: .trailing, title: "")
            var desc = ""
            if index == 1 {
                self.titleLabel.text =  (Utility().language().value(forKey: "check-in") as? String ?? "")
                if type != "reservation" {
                    desc = "\(Utility().timeStampWithDateFormat(timeStamp: "\(result.startDate ?? 0)", dateFormat: "dd MMM hh:mm aa"))"
                }
            }
            else {
                self.titleLabel.text = (Utility().language().value(forKey: "check-out") as? String ?? "")
                if type != "reservation" {
                    desc = "\(Utility().timeStampWithDateFormat(timeStamp: "\(result.endDate ?? 0)", dateFormat: "dd MMM hh:mm aa"))"
                }
            }
            if type != "reservation" {
                self.descButton.setTitle(desc, for: .normal)
            }
        }
        else {
            self.productStackView.isHidden = true
            self.listDetailStackView.isHidden = true
            self.listDetailsTwoStackView.isHidden = true
            self.aboutStackView.isHidden = false
            self.productButton.isHidden = true
            self.aboutLabelHeightConst.priority = .defaultLow
            self.readMoreButton.isHidden = true
            self.aboutDescLabel.numberOfLines = 0
            if index == 7 {
                self.aboutTitleLabel.text = "\(Utility().language().value(forKey: "cancellation") as? String ?? "cancellation") : \(result.cancellationType ?? "")"
                self.aboutDescLabel.text = result.cancellationPolicy

            }
        }
    }
    func loadPaymentView(index: Int, viewData: PayResult, title: String) {
        self.titleLabel.config(color: UIColor(named: "third_text") ?? .white, font: regularFont, align: .left, text: title)
        self.descButton.config(color: UIColor(named: "primary_text") ?? .white, font: regularFont, align: .trailing, title: "")
        self.productStackView.isHidden = true
        self.listDetailStackView.isHidden = true
        self.listDetailsTwoStackView.isHidden = false
        self.aboutStackView.isHidden = true
        self.deviderView.isHidden = true
        var desc = ""
        let currency = self.appDelegate.isGuest ? (viewData.currency ?? "") : (viewData.listCurrency ?? "")
        if index == 0 {
            self.titleLabel.isUserInteractionEnabled = false
            /*
            if viewData.totalDays < 1 {
                let days:Int = Int(24 * viewData.totalDays)
                self.titleLabel.text = "\(viewData.listCurrency ?? "")\(String(format: "%.2f", viewData.averagePrice ?? 0)) x \(days) hrs"
            }else {
                self.titleLabel.text = "\(viewData.listCurrency ?? "")\(String(format: "%.2f", viewData.averagePrice ?? 0)) x \(String(format: "%.1f", viewData.totalDays ?? 0)) days"
            }
            */
            
            if viewData.totalDays < 1 {
                let isoDate = "\(Utility().timeStampWithDateFormat(timeStamp: "\(viewData.startDate ?? 0)", dateFormat: "MM/dd/yyyy HH:mm"))"
                let isoDate1 = "\(Utility().timeStampWithDateFormat(timeStamp: "\(viewData.endDate ?? 0)", dateFormat: "MM/dd/yyyy HH:mm"))"
                
                print("isoDate:\(isoDate) isoDate1:\(isoDate1)")
                let dateFormatter = DateFormatter()
                dateFormatter.timeZone = TimeZone.current
             //   dateFormatter.locale = Locale(identifier: "en_US_POSIX") // set locale to reliable US_POSIX
                dateFormatter.dateFormat = "MM/dd/yyyy HH:mm"
                let date = dateFormatter.date(from:isoDate)
                let date1 = dateFormatter.date(from:isoDate1)
                print("date:\(date) date1:\(date1)")
                let diff = self.calendar.dateComponents([.hour], from: date!, to: date1!).hour
                let diff1 = self.calendar.dateComponents([.minute], from: date!, to: date1!).minute
                let diff2 : Double = Double((Double(diff1 ?? 0))/60)
                
                print("diff:\(diff ?? 0) \(Double(diff ?? 0) <= 1) \(Double(diff ?? 0) <= 1.0)")
                print((Double(viewData.averagePrice ?? 0))/24)
                let days:Double = Double(24 * viewData.totalDays)
                let Dprice = (Double(viewData.averagePrice ?? 0))
                var format = ""
                if (diff1 ?? 0)%60 == 0{
                    format = "0f"
                }else {
                    format = "1f"
                }
                /* For Phase II */
                if (diff2 <= 1 || diff2 <= 1.0) && (Double(days) <= 1 || Double(days) <= 1.0){
                   // self.titleLabel.text = "\(viewData.listCurrency ?? "")\(String(format: "%.2f", viewData.averagePrice ?? 0)) x \(String(format: "%.\(format)", diff2)) hr"
                    /*self.titleLabel.text = "\(viewData.listCurrency ?? "")\(Double(viewData.averagePrice ?? 0).removeZerosFromEnd()) x \(Double(diff2).removeZerosFromEnd()) hr"*/
//                    self.rental_fee = "\(Double(diff2).removeZerosFromEnd()) hr"
                    self.titleLabel.text = ("\(viewData.listCurrency ?? "")\(Dprice.removeZerosFromEnd())" +  " x \(Double(diff2).removeZerosFromEnd()) hr")
                    
                }else{
                   // self.titleLabel.text = "\(viewData.listCurrency ?? "")\(String(format: "%.2f", viewData.averagePrice ?? 0)) x \(String(format: "%.\(format)", diff2)) hrs"
                    /*self.titleLabel.text = "\(viewData.listCurrency ?? "")\(Double(viewData.averagePrice ?? 0).removeZerosFromEnd()) x \(Double(diff2).removeZerosFromEnd()) hrs"*/
//                    self.rental_fee = "\(Double(diff2).removeZerosFromEnd()) hrs"
                    self.titleLabel.text = ("\(viewData.listCurrency ?? "")\(Dprice.removeZerosFromEnd())" +  " x \(Double(diff2).removeZerosFromEnd()) hrs")
                }
            }else if viewData.totalDays == 1{
                //self.titleLabel.text = "\(viewData.listCurrency ?? "")\(String(format: "%.2f", viewData.averagePrice ?? 0)) x \(String(format: "%.1f", viewData.totalDays ?? 0)) day"
                self.titleLabel.text = "\(viewData.listCurrency ?? "")\(Double(viewData.averagePrice ?? 0).removeZerosFromEnd()) x \(viewData.totalDays.removeZerosFromEnd()) day"
//                self.rental_fee = "\(viewData.totalDays.removeZerosFromEnd()) day"
            }else {
                //self.titleLabel.text = "\(viewData.listCurrency ?? "")\(String(format: "%.2f", viewData.averagePrice ?? 0)) x \(String(format: "%.1f", viewData.totalDays ?? 0)) days"
                self.titleLabel.text = "\(viewData.listCurrency ?? "")\(Double(viewData.averagePrice ?? 0).removeZerosFromEnd()) x \(viewData.totalDays.removeZerosFromEnd()) days"
//                self.rental_fee = "\(viewData.totalDays.removeZerosFromEnd()) days"
            }
            /*
            if viewData.totalDays < 1{
                let days:Int = Int(24 * viewData.totalDays)
                if Double(days) <= 1 || Double(days) <= 1.0{
                    self.titleLabel.text = "\(viewData.listCurrency ?? "")\(String(format: "%.2f", viewData.averagePrice ?? 0)) x \(days) hr"
                }else{
                    self.titleLabel.text = "\(viewData.listCurrency ?? "")\(String(format: "%.2f", viewData.averagePrice ?? 0)) x \(days) hrs"
                }
            }else if viewData.totalDays == 1{
                self.titleLabel.text = "\(viewData.listCurrency ?? "")\(String(format: "%.2f", viewData.averagePrice ?? 0)) x \(String(format: "%.1f", viewData.totalDays ?? 0)) day"
            }else {
                self.titleLabel.text = "\(viewData.listCurrency ?? "")\(String(format: "%.2f", viewData.averagePrice ?? 0)) x \(String(format: "%.1f", viewData.totalDays ?? 0)) days"
            }
            */
            
           // desc = String(format: "%.2f", viewData.stayFee ?? 0)
            desc = Double(viewData.stayFee ?? 0).removeZerosFromEnd()
            self.descButton.setTitle(currency + desc, for: .normal)
            
        }
        else if index == 1 {
            //desc = String(format: "%.2f", viewData.securityDeposit ?? 0)
            desc = Double(viewData.securityDeposit ?? 0).removeZerosFromEnd()
            self.descButton.setTitle(currency + desc, for: .normal)
        }
        else if index == 2 {
            self.titleLabel.isUserInteractionEnabled = false
            if viewData.hostId != "\((UserDefaultModule().getCurrentUserID() ?? ""))" {
               // desc = String(format: "%.2f", viewData.siteFee ?? 0)
                desc = Double(viewData.siteFee ?? 0).removeZerosFromEnd()
                self.descButton.setTitle(currency + desc, for: .normal)
            }else {
               // desc = String(format: "%.2f", viewData.commissionFee ?? 0)
                desc = Double(viewData.commissionFee ?? 0).removeZerosFromEnd()
                self.descButton.setTitle("-\(currency + desc)", for: .normal)
            }
        }
        else {
            self.titleLabel.isUserInteractionEnabled = false
            self.descButton.setTitleColor(UIColor(named: "accent") ?? .white, for: .normal)
            self.titleLabel.textColor = UIColor(named: "TitleColor") ?? .white
            self.titleLabel.font = headerFont
            if viewData.hostId != "\((UserDefaultModule().getCurrentUserID() ?? ""))" {
               // desc = String(format: "%.2f", Double(viewData.grandTotal ?? "0") ?? 0)
                desc = Double(viewData.grandTotal ?? "0")?.removeZerosFromEnd() ?? "0"
            }else {
                let commissionfee = Double(viewData.commissionFee ?? 0)
                let stayfee = Double(viewData.stayFee ?? 0)
                let securityfee = Double(viewData.securityDeposit ?? 0)
                let total = (stayfee - commissionfee) + securityfee
                print("total fees: \(total)")
               // desc = String(format: "%.2f", Double(total))
                desc = Double(total).removeZerosFromEnd(min: 2)
            }
            self.descButton.setTitle(currency + desc, for: .normal)
        }
    }
}
extension DetailListHeaderTableViewCell{
    func getImageWithData(_ imageName: String?,onSuccess: ((Data?)->Void)?){
        if let categoryImg = imageName,let url = URL(string: categoryImg) {
            URLSession.shared.dataTask(with: url) { (data, response, error) in
                DispatchQueue.main.async {
                    guard let imageData = data else{
                        onSuccess?(nil)
                        return
                    }
                    onSuccess?(imageData)
                }
            }.resume()
        }else{
            onSuccess?(nil)
        }
    }
    func setCategoryWithIcon(_ category_name: String,data imageData: Data?){
        let imageAttachment = NSTextAttachment()
        if let imageData{
            imageAttachment.image = UIImage(data: imageData)
        }
        // Set bound to reposition
        let imageOffsetY: CGFloat = -5.0
        imageAttachment.bounds = CGRect(x: 0, y: imageOffsetY, width: 30, height: 30)
        // Create string with attachment
        let attachmentString = NSAttributedString(attachment: imageAttachment)
        // Initialize mutable string
        let completeText = NSMutableAttributedString(string: "")
        // Add image to mutable string
        completeText.append(attachmentString)
        // Add your text to mutable string
        let textAfterIcon0 = NSAttributedString(string: "\(" ")")
        completeText.append(textAfterIcon0)
        let textAfterIcon = NSAttributedString(string: category_name)
        completeText.append(textAfterIcon)
        self.listDetailLabel.attributedText = completeText
    }
}
extension String{
    var localized: String{
        return (Utility.shared.language().value(forKey: self) as? String ?? self)
    }
}
