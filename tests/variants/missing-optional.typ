// Missing optional details: no picture, positions, address, or contacts.
#import "_common.typ": *
#import "/src/lib.typ": setup
#let p = setup(style: (:), date: date, personal: (first-name: "Jane", last-name: "Doe"))
#show: p.resume
= Experience
#(p.experience-entry)(title: "Engineer")[]
#(p.experience-entry)(date: "2020", location: "Remote")[Body only.]
#(p.certificates)((name: "Only a name"))
#(p.skills)((Empty: (), Tools: ("Git",)))
