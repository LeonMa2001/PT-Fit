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
    var clientList: [Client] = []
    var currentClientList: [Client] = []
    var authController: Auth
    var trainerTeam: TrainerTeam
    var database: Firestore
    var trainersRef: CollectionReference?
    var trainerTeamRef: CollectionReference?
    var clientsRef: CollectionReference?
    var currentClientsRef: CollectionReference?
    var currentUser: FirebaseAuth.User?
    var currentUserTrainerID: String?
    var currentUserClientID: String?
    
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
            self.setupClientListener()
            self.setupCurrentClientListener()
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
    
    func addClient(name: String, age: Int, contactNumber: String) -> Client {
        
        let client = Client()
        client.name = name
        client.age = age
        client.contactNumber = contactNumber
        
        do {
            if let clientsRef = try clientsRef?.addDocument(from: client) {
                client.id = clientsRef.documentID
                print("Added to client ref")
            }
        } catch {
            print("Failed to serialize client")
        }
        return client
    }
    
    func addCurrentClient(name: String, age: Int, contactNumber: String) -> Client {
        
        
        
        let client = Client()
        client.name = name
        client.age = age
        client.contactNumber = contactNumber
        
        do {
            if let currentClientsRef = try currentClientsRef?.addDocument(from: client) {
                client.id = currentClientsRef.documentID
                clientsRef?.document(client.id ?? "-1").delete { error in
                    if let error = error {
                        print("Failed to delete existing trainer: \(error.localizedDescription)")
                    } else {
                        print("Successfully deleted existing trainer")
                        self.currentUserTrainerID = nil
                    }
                }
                print("Added to current client ref")
            }
        } catch {
            print("Failed to serialize client")
        }
        return client
    }
    
    func deleteClient(client: Client) {
        if let clientID = client.id {
            clientsRef?.document(clientID).delete()
        }
    }
    
    func deleteCurrentClient(client: Client) {
        if let clientID = client.id {
            currentClientsRef?.document(clientID).delete()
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
    
    func getClientByID(_ id: String) -> Client?{
        for client in clientList {
        if client.id == id {
        return client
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
    
    func setupClientListener() {
        // Initialize the reference to the 'clients' collection in Firestore
        clientsRef = database.collection("clients")
        
        // Set up a snapshot listener to listen for changes in the 'TrainersDB' collection
        clientsRef?.addSnapshotListener { (querySnapshot, error) in
            // Handle the case where the snapshot could not be retrieved
            guard let querySnapshot = querySnapshot else {
                print("Failed to fetch documents with error: \(String(describing: error))")
                return
            }

            // Parse the retrieved snapshot using a dedicated method
            self.parseClientsSnapshot(snapshot: querySnapshot)
            
            /*
            if self.clientTeamRef == nil {
                self.setupTeamListener()
            }
            */
        }
    }
    
    func setupCurrentClientListener() {
        // Initialize the reference to the 'clients' collection in Firestore
        currentClientsRef = database.collection("currentClients")
        
        // Set up a snapshot listener to listen for changes in the 'TrainersDB' collection
        currentClientsRef?.addSnapshotListener { (querySnapshot, error) in
            // Handle the case where the snapshot could not be retrieved
            guard let querySnapshot = querySnapshot else {
                print("Failed to fetch documents with error: \(String(describing: error))")
                return
            }

            // Parse the retrieved snapshot using a dedicated method
            self.parseCurrentClientsSnapshot(snapshot: querySnapshot)
            
            /*
            if self.clientTeamRef == nil {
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
    
    func parseClientsSnapshot(snapshot: QuerySnapshot) {
        snapshot.documentChanges.forEach { change in
            var client: Client
            do {
                client = try change.document.data(as: Client.self)
                print("Successfully parsed client: \(client)")
            } catch {
                print("Error parsing client: \(error.localizedDescription)")
                fatalError("Unable to decode client: \(error.localizedDescription)")
            }

            if change.type == .added {
                clientList.insert(client, at: Int(change.newIndex))
                print("Client added at index \(change.newIndex): \(client)")
                print(clientList)
            } else if change.type == .modified {
                clientList.remove(at: Int(change.oldIndex))
                clientList.insert(client, at: Int(change.newIndex))
                print("Client modified from index \(change.oldIndex) to \(change.newIndex): \(client)")
            } else if change.type == .removed {
                clientList.remove(at: Int(change.oldIndex))
                print("Client removed from index \(change.oldIndex): \(client)")
            }
            
            listeners.invoke { listener in
                if listener.listenerType == .clients || listener.listenerType == .all {
                    listener.onClientListChange(change: .update, clients: clientList)
                    print("Listener notified of client list change")
                }
            }
        }
    }
    
    func parseCurrentClientsSnapshot(snapshot: QuerySnapshot) {
        snapshot.documentChanges.forEach { change in
            var currentClient: Client
            do {
                currentClient = try change.document.data(as: Client.self)
                print("Successfully parsed current client: \(currentClient)")
            } catch {
                print("Error parsing current client: \(error.localizedDescription)")
                fatalError("Unable to decode current client: \(error.localizedDescription)")
            }

            if change.type == .added {
                currentClientList.insert(currentClient, at: Int(change.newIndex))
                print("Client added at index \(change.newIndex): \(currentClient)")
                print(clientList)
            } else if change.type == .modified {
                currentClientList.remove(at: Int(change.oldIndex))
                currentClientList.insert(currentClient, at: Int(change.newIndex))
                print("Client modified from index \(change.oldIndex) to \(change.newIndex): \(currentClient)")
            } else if change.type == .removed {
                currentClientList.remove(at: Int(change.oldIndex))
                print("Client removed from index \(change.oldIndex): \(currentClient)")
            }
            
            listeners.invoke { listener in
                if listener.listenerType == .clients || listener.listenerType == .all {
                    listener.onClientListChange(change: .update, clients: clientList)
                    print("Listener notified of client list change")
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
    
    func fetchAllClients(completion: @escaping ([Client]) -> Void) {
        let db = Firestore.firestore()
        db.collection("clients").getDocuments { (querySnapshot, error) in
            if let error = error {
                print("Error getting clients: \(error.localizedDescription)")
                completion([])
                return
            }
            self.clientList = querySnapshot?.documents.compactMap { document in
                try? document.data(as: Client.self)
            } ?? []
            completion(self.clientList)
        }
    }
    
    func fetchAllCurrentClients(completion: @escaping ([Client]) -> Void) {
        let db = Firestore.firestore()
        db.collection("currentClients").getDocuments { (querySnapshot, error) in
            if let error = error {
                print("Error getting clients: \(error.localizedDescription)")
                completion([])
                return
            }
            self.currentClientList = querySnapshot?.documents.compactMap { document in
                try? document.data(as: Client.self)
            } ?? []
            completion(self.currentClientList)
        }
    }
    
    func getNumberOfClientRequests(completion: @escaping (Int, Error?) -> Void) {
        let db = Firestore.firestore()
        db.collection("clients").getDocuments { snapshot, error in
            if let error = error {
                completion(0, error)
            } else {
                let count = snapshot?.documents.count ?? 0
                completion(count, nil)
            }
        }
    }
    
}
