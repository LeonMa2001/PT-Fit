//
//  FirebaseController.swift
//  FIT3178-Project-PT-Fit
//
//  Created by Leon Ma on 30/4/2024.
//

import Foundation
import Firebase
import FirebaseFirestoreSwift

class FirebaseController: NSObject, DatabaseProtocol{
    var DEFAULT_TEAM_NAME = "Default Team"
    var listeners = MulticastDelegate<DatabaseListener>()
    var trainerList: [Trainer] = []
    var authController: Auth
    var trainerTeam: TrainerTeam
    var database: Firestore
    var trainersRef: CollectionReference?
    var trainerTeamRef: CollectionReference?
    var clientsRef: CollectionReference?
    var currentUser: FirebaseAuth.User?
    var currentUserTrainerID: String?
    
    override init() {
        FirebaseApp.configure()
        authController = Auth.auth()
        database = Firestore.firestore()
        trainerTeam = TrainerTeam()
        
        super.init()
        Task {
            do {
                let authDataResult = try await authController.signInAnonymously()
                currentUser = authDataResult.user
            } catch {
                fatalError("Firebase Authentication Failed with Error \(error.localizedDescription)")
            }
            self.setupTrainerListener()
        }
        
    }
    
    func cleanup() {
        // Intentionally left empty as per instructions
    }

    func addListener(listener: DatabaseListener) {
        // Add the listener to the MulticastDelegate listeners collection
        listeners.addDelegate(listener)
        
        // If the listener is interested in team changes or all changes
        if listener.listenerType == .trainerTeam || listener.listenerType == .all {
            // Notify the listener about the current state of teams
            listener.onTrainerListChange(change: .update, trainers: trainerList)
        }
    }

    func removeListener(listener: DatabaseListener) {
        listeners.removeDelegate(listener)
    }

    func addTrainer(name: String, age: Int, cost: Int, information: String, preferredArrangement: Int) -> Trainer {
        
        if let existingTrainerID = currentUserTrainerID {
            trainersRef?.document(existingTrainerID).delete { error in
                if let error = error {
                    print("Failed to delete existing trainer: \(error.localizedDescription)")
                } else {
                    print("Successfully deleted existing trainer")
                    self.currentUserTrainerID = nil
                }
            }
        }
        
        let trainer = Trainer()
        trainer.name = name
        trainer.age = age
        trainer.cost = cost
        trainer.information = information
        trainer.preferredArrangement = preferredArrangement
        trainer.rating = Int.random(in: 1...5)
        
        
        do {
            if let trainerRef = try trainersRef?.addDocument(from: trainer) {
                trainer.id = trainerRef.documentID
                currentUserTrainerID = trainer.id
            }
        } catch {
            print("Failed to serialize trainer")
        }
        return trainer
    }

    func deleteTrainer(trainer: Trainer) {
        if let trainerID = trainer.id {
        trainersRef?.document(trainerID).delete()
        }
    }

    
    // MARK: - Firebase Controller Specific m=Methods
    func getTrainerByID(_ id: String) -> Trainer?{
        for trainer in trainerList {
        if trainer.id == id {
        return trainer
        }
        }
        return nil
    }
    func setupTrainerListener() {
        // Initialize the reference to the 'trainers' collection in Firestore
        trainersRef = database.collection("trainers")
        
        // Set up a snapshot listener to listen for changes in the 'TrainersDB' collection
        trainersRef?.addSnapshotListener { (querySnapshot, error) in
            // Handle the case where the snapshot could not be retrieved
            guard let querySnapshot = querySnapshot else {
                print("Failed to fetch documents with error: \(String(describing: error))")
                return
            }

            // Parse the retrieved snapshot using a dedicated method
            self.parseTrainersSnapshot(snapshot: querySnapshot)
            
            /*
            if self.trainerTeamRef == nil {
                self.setupTeamListener()
            }
            */
        }
    }


    func parseTrainersSnapshot(snapshot: QuerySnapshot) {
        snapshot.documentChanges.forEach { change in
            var trainer: Trainer
            do {
                trainer = try change.document.data(as: Trainer.self)
                print("Successfully parsed trainer: \(trainer)")
            } catch {
                print("Error parsing trainer: \(error.localizedDescription)")
                fatalError("Unable to decode trainer: \(error.localizedDescription)")
            }

            if change.type == .added {
                trainerList.insert(trainer, at: Int(change.newIndex))
                print("Trainer added at index \(change.newIndex): \(trainer)")
                print(trainerList)
            } else if change.type == .modified {
                trainerList.remove(at: Int(change.oldIndex))
                trainerList.insert(trainer, at: Int(change.newIndex))
                print("Trainer modified from index \(change.oldIndex) to \(change.newIndex): \(trainer)")
            } else if change.type == .removed {
                trainerList.remove(at: Int(change.oldIndex))
                print("Trainer removed from index \(change.oldIndex): \(trainer)")
            }
            
            listeners.invoke { listener in
                if listener.listenerType == .trainers || listener.listenerType == .all {
                    listener.onTrainerListChange(change: .update, trainers: trainerList)
                    print("Listener notified of trainer list change")
                }
            }
        }
    }
    
    func fetchAllTrainers(completion: @escaping ([Trainer]) -> Void) {
        let db = Firestore.firestore()
        db.collection("trainers").getDocuments { (querySnapshot, error) in
            if let error = error {
                print("Error getting trainers: \(error.localizedDescription)")
                completion([])
                return
            }
            self.trainerList = querySnapshot?.documents.compactMap { document in
                try? document.data(as: Trainer.self)
            } ?? []
            completion(self.trainerList)
        }
    }
    
    /*
    func parseTeamSnapshot(snapshot: QueryDocumentSnapshot) {
        trainerTeam = TrainerTeam()
        trainerTeam.name = snapshot.data()["name"] as? String
        trainerTeam.id = snapshot.documentID

        if let trainerReferences = snapshot.data()["TrainersDB"] as? [DocumentReference] {
            for reference in trainerReferences {
                if let trainer = getTrainerByID(reference.documentID) {
                    trainerTeam.trainers.append(trainer)
                }
            }
        }

        listeners.invoke { listener in
            if listener.listenerType == .trainerTeam || listener.listenerType == .all {
                listener.onTeamChange(change: .update, teamTrainers: trainerTeam.trainers)
            }
        }
    }
     */
    
    /*
    func setupTeamListener() {
        // Initialize the reference to the 'teams' collection in Firestore
        trainerTeamRef = database.collection("teams")

        // Set up a snapshot listener to listen for changes in the teams collection
        // Specifically filtering to listen for the default team
        trainerTeamRef?.whereField("name", isEqualTo: DEFAULT_TEAM_NAME).addSnapshotListener { (querySnapshot, error) in
            // Handle the case where the snapshot could not be retrieved
            guard let querySnapshot = querySnapshot, let teamSnapshot = querySnapshot.documents.first else {
                print("Error fetching teams: \(String(describing: error))")
                return
            }

            // Parse the retrieved snapshot of the team using a dedicated method
            self.parseTeamSnapshot(snapshot: teamSnapshot)
        }
    }
     */
}
