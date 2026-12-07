#set text(font: "Linux Libertine", 11pt)
#set page(
  margin: (top: 5%, bottom: 5%, x: 2cm),
  footer: context {
  if counter(page).get().first() > 1 [
      #text(0.8em, author)
      #h(1fr)
      #counter(page).display("1 / 1", both: true) 
  ]
  },
)
#set par(
  justify: true,
)


= Description de jeu

== Mechaniques



== Technologies

== Esthétiques

== Histoire