//
//  CoreDataStack.swift
//  GalleryApp
//
//  Created by Maksim Sazanovich
//

import CoreData

final class CoreDataStack {
    let persistentContainer: NSPersistentContainer

    lazy var viewContext: NSManagedObjectContext = persistentContainer.viewContext

    init(inMemory: Bool = false) {
        persistentContainer = NSPersistentContainer(name: "GalleryApp")

        if inMemory {
            let description = NSPersistentStoreDescription()
            description.url = URL(fileURLWithPath: "/dev/null")
            persistentContainer.persistentStoreDescriptions = [description]
        }

        persistentContainer.loadPersistentStores(completionHandler: { (_, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })

        viewContext.automaticallyMergesChangesFromParent = true
        viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    func saveContext() {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }
}
