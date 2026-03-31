
import UIKit

class ReviewAndPayTableViewCell: UITableViewCell {
    
    @IBOutlet weak var claimLabel: UILabel!
    @IBOutlet weak var claimView: UIView!
    
    @IBOutlet weak var acceptView: UIView!
    @IBOutlet weak var acceptLabel: UILabel!
        
    @IBOutlet weak var chatLabel: UILabel!
    @IBOutlet weak var chatView: UIView!
    
    @IBOutlet weak var declineView: UIView!
    @IBOutlet weak var declineLabel: UILabel!
    
    @IBOutlet weak var shadowView: UIView!
    @IBOutlet weak var cardImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    
    @IBOutlet weak var cancelimageView: UIImageView!
    @IBOutlet weak var cancelLabel: UILabel!
    @IBOutlet weak var cancelView: UIView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {

        self.cancelView.backgroundColor = UIColor(named: "accent") ?? .white
        self.cancelView.cornerViewMiniumRadius()
        self.cancelView.isUserInteractionEnabled = true
        
        self.shadowView.backgroundColor = UIColor(named: "accent") ?? .white
        self.shadowView.cornerViewMiniumRadius()
        self.shadowView.isUserInteractionEnabled = true

        self.declineView.backgroundColor = UIColor(named: "accent") ?? .white
        self.declineView.cornerViewMiniumRadius()
        self.declineView.isUserInteractionEnabled = true

        self.acceptView.backgroundColor = UIColor(named: "accent") ?? .white
        self.acceptView.cornerViewMiniumRadius()
        self.acceptView.isUserInteractionEnabled = true

        self.claimView.backgroundColor = UIColor(named: "accent") ?? .white
        self.claimView.cornerViewMiniumRadius()
        self.claimView.isUserInteractionEnabled = true

        self.chatView.backgroundColor = UIColor(named: "accent") ?? .white
        self.chatView.cornerViewMiniumRadius()
        self.chatView.isUserInteractionEnabled = true
        
        self.titleLabel.config(color: UIColor(named: "White") ?? .white, font: fontsemi16, align: .center, text: "pay")
        self.cancelLabel.config(color: UIColor(named: "White") ?? .white, font: fontsemi16, align: .center, text: "cancel")
        self.declineLabel.config(color: UIColor(named: "White") ?? .white, font: fontsemi16, align: .center, text: "decline")
        self.acceptLabel.config(color: UIColor(named: "White") ?? .white, font: fontsemi16, align: .center, text: "accept")
        self.claimLabel.config(color: UIColor(named: "White") ?? .white, font: fontsemi16, align: .center, text: "accept")

        self.chatLabel.config(color: UIColor(named: "White") ?? .white, font: fontsemi16, align: .center, text: "chat")

    }
    func loadReviewAndPayData(result: PayResult, isFrom: String) {
        
        print("reviewstatus_cancelStatus:\(result.cancelStatus)")
        print("reviewstatus_acceptStatus:\(result.acceptStatus)")
        print("reviewstatus_claimStatus:\(result.claimStatus)")
        print("reviewstatus_status:\(result.status)")
        
        self.cancelView.isHidden = true
        self.shadowView.isHidden = true
        self.chatView.isHidden = true
        self.acceptView.isHidden = true
        self.declineView.isHidden = true

        if isFrom != "DetailListViewController" {
            self.chatView.isHidden = false
        }
        
        if (UserDefaultModule().getCurrentUserID() as String? ?? "") != result.hostId {
            
            if result.cancelStatus {
                self.cancelView.isHidden = false
            }
            if (result.status.lowercased() == "inquiry" || isFrom == "DetailListViewController") {
                self.shadowView.isHidden = false
            }
        }
        else {
            if result.status.lowercased() == "Requested".lowercased() {
                if result.acceptStatus == false {
                    self.acceptView.isHidden = true
                    self.declineView.isHidden = true
                    if result.decline_status {
                        self.cancelView.isHidden = false
                    }else{
                        self.cancelView.isHidden = true
                    }
                }
                else {
                    self.acceptView.isHidden = false
                    self.declineView.isHidden = false
                }
            }
            if result.status.lowercased() == "Accepted".lowercased() {
                if result.decline_status {
                    self.cancelView.isHidden = false
                }else {
                    self.cancelView.isHidden = true
                }
            }
            
        }
        
        if result.claimStatus {
            self.claimView.isHidden = false
        }
        else {
            self.claimView.isHidden = true
        }
        
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
