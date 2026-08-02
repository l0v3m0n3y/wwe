# wwe
web api for wwe.com World Wrestling Entertainment (WWE) is an American professional wrestling promotion. The largest wrestling promotion in the world
# main
```swift
import Foundation
import wwe

let wwe = WWE()

do {
    let superstarsList = try await wwe.getTalentSuperstar()
    print(superstarsList)
} catch {
    print("Error: \(error)")
}
```

# Launch (your script)
```
swift run
```
