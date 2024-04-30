//
//  Team.swift
//  FIT3178-W03-Lab
//
//  Created by Leon Ma on 17/4/2024.
//

import UIKit
import Firebase
import FirebaseFirestoreSwift
class TrainerTeam: NSObject, Codable {
    @DocumentID var id: String?
    @DocumentID var name: String?
    var trainers: [Trainer] = []
}
