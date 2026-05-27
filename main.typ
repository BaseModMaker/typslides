#import "@preview/typslides:1.3.3": *

#let overlay(img, color) = layout(bounds => {
  let size = measure(img, ..bounds)
  place(top + left)[img]
  place(top + left)[
    #block(width: size.width, height: size.height, fill: color)
  ]
})

// ------------------------------------------------------------
// Project configuration
// ------------------------------------------------------------
#show: typslides.with(
  ratio: "16-9",
  theme: "bluey",
  font: "Fira Sans",
  font-size: 20pt,
  link-style: "color",
  show-progress: true,
)

// ------------------------------------------------------------
// Visual helpers
// ------------------------------------------------------------

#let blue = rgb("#174A9C")
#let dark-blue = rgb("#0D2E63")
#let light-blue = rgb("#EAF2FF")
#let pale-blue = rgb("#F6FAFF")
#let yellow = rgb("#FFF1CF")
#let green = rgb("#EFFFF1")
#let red = rgb("#FFE6E6")
#let purple = rgb("#F3ECFF")
#let gray = rgb("#F2F4F7")
#let white = rgb("#FFFFFF")

#let arrow = text(size: 28pt, weight: "bold", fill: blue)[→]
#let down = text(size: 24pt, weight: "bold", fill: blue)[↓]

#let card(title, body, fill: light-blue) = block(
  radius: 10pt,
  inset: 11pt,
  fill: fill,
  stroke: 1pt + blue,
)[
  #text(weight: "bold", fill: blue)[#title]
  #v(0.25em)
  #body
]

#let mini-card(title, body, fill: light-blue) = block(
  radius: 9pt,
  inset: 9pt,
  fill: fill,
  stroke: 0.8pt + blue,
)[
  #text(size: 14pt, weight: "bold", fill: blue)[#title]
  #v(0.15em)
  #text(size: 12.5pt)[#body]
]

#let pill(body, fill: light-blue) = block(
  inset: (x: 10pt, y: 5pt),
  radius: 18pt,
  fill: fill,
  stroke: 0.8pt + blue,
)[
  #text(size: 13.5pt, weight: "bold", fill: blue)[#body]
]

#let timebox(body, fill: light-blue, width: 1.8cm) = rect(
  width: width,
  height: 0.7cm,
  fill: fill,
  stroke: 0.8pt + blue,
  radius: 5pt,
)[
  #align(center + horizon)[
    #text(size: 10.5pt, weight: "bold")[#body]
  ]
]

#let metric(name, desc, fill: light-blue) = block(
  radius: 10pt,
  inset: 10pt,
  fill: fill,
  stroke: 0.8pt + blue,
)[
  #align(center)[
    #text(size: 19pt, weight: "bold", fill: blue)[#name]
    #v(0.25em)
    #text(size: 12pt)[#desc]
  ]
]

// ------------------------------------------------------------
// Slide 1 / 7
// ------------------------------------------------------------

#blank-slide[
  #place(right + bottom, dx: 7cm, dy: 7cm)[
    #rotate(-45deg)[
      #block(
        width: 20cm,
        height: 20cm,
      )[
        #image("ulb_seal.png", width: 15cm)
      ]
    ]
  ]

  #align(left + horizon)[
    #text(size: 40pt, weight: "bold")[
      Practical Evaluation of the Non-Resumable Model
    ]

    #v(-1cm)

    #text(size: 23pt)[
      A feasibility study on real operating systems and hardware
    ]

    #rect(width: 100%, height: 2pt, fill: blue)

    #text(size: 20pt)[
      Basile Donnay
    ]

    #v(0.25cm)

    #text(size: 17pt, fill: blue)[
      Supervisor: Joël Goossens — MEMO-F-403
    ]
  ]
]

// ------------------------------------------------------------
// Slide 2 / 7
// Requirement: situation in the domain
// ------------------------------------------------------------

#slide(title: "1. Situation in the domain", outlined: true)[

  #cols(columns: (1fr, 1fr), gutter: 1em)[

    #card("Real-time systems", [
      A result is only correct if it arrives #stress("before its deadline").

      #v(0.35em)

      Typical domains:
      #v(0.2em)
      - automotive control
      - robotics
      - avionics
      - industrial automation
      - medical devices
    ])

    #v(0.5em)

    #card("Classical model", [
      Tasks are usually described by:

      #v(0.25em)
      #align(center)[
        #pill("execution time")
        #h(0.15cm)
        #pill("period")
        #h(0.15cm)
        #pill("deadline")
        #h(0.15cm)
        #pill("priority")
      ]

      #v(0.4em)

      But this hides many real execution costs.
    ], fill: gray)

  ][

    #align(center)[
      #text(size: 19pt, weight: "bold", fill: blue)[Ideal scheduling view]

      #v(0.4em)

      #stack(dir: ltr, spacing: 0.12cm)[
        #timebox("Task A", fill: green, width: 2.0cm)
        #timebox("Task B", fill: green, width: 2.0cm)
        #timebox("Task C", fill: green, width: 2.0cm)
      ]

      #v(0.55em)
      #down
      #v(0.55em)

      #text(size: 19pt, weight: "bold", fill: blue)[Real execution view]

      #v(0.4em)

      #stack(dir: ltr, spacing: 0.08cm)[
        #timebox("switch", fill: yellow, width: 1.2cm)
        #timebox("load", fill: yellow, width: 1.2cm)
        #timebox("exec", fill: green, width: 1.4cm)
        #timebox("interrupt", fill: red, width: 1.5cm)
        #timebox("resume", fill: yellow, width: 1.4cm)
        #timebox("exec", fill: green, width: 1.4cm)
      ]

      #v(0.7em)

      #framed[
        #stress("Key point:") preemption is not free.
      ]
    ]
  ]
]

// ------------------------------------------------------------
// Slide 3 / 7
// ------------------------------------------------------------

#slide(title: "2. The non-resumable model", outlined: true)[

  #align(center)[
    #text(size: 22pt, weight: "bold", fill: blue)[
      Some operations must restart if they are interrupted.
    ]
  ]

  #v(0.75em)

  #align(center)[
    #stack(dir: ltr, spacing: 0.11cm)[
      #pill("release")
      #arrow
      #timebox("starting delay", fill: yellow, width: 2.3cm)
      #timebox("execution", fill: green, width: 1.8cm)
      #timebox("preemption", fill: red, width: 1.8cm)
      #timebox("resuming delay", fill: yellow, width: 2.3cm)
      #timebox("execution", fill: green, width: 1.8cm)
      #arrow
      #pill("finish")
    ]
  ]

  #v(0.9em)

  #cols(columns: (1fr, 1fr), gutter: 1em)[

    #card("Starting delay", [
      Paid before a task starts executing.

      #v(0.25em)

      Examples:
      - loading task state
      - initialization
      - security check
    ], fill: yellow)

  ][

    #card("Resuming delay", [
      Paid when a preempted task resumes.

      #v(0.25em)

      Examples:
      - restoring context
      - reloading resources
      - validating state
    ], fill: yellow)

  ]

  #v(0.8em)

  #framed[
    In this model, overhead is not just added to execution time:
    it has its own behavior.
  ]
]

// ------------------------------------------------------------
// Slide 4 / 7
// Requirement: situation in the domain + gap
// ------------------------------------------------------------

#slide(title: "3. What is known, and what is missing", outlined: true)[

  #cols(columns: (1fr, 0.18fr, 1fr), gutter: 0.55em)[

    #card("Theory already provides", [
      - schedulability reasoning
      - finite simulation intervals
      - response-time bounds
      - starting/resuming delay models
      - more realistic preemption costs
    ], fill: green)

  ][
    #align(center + horizon)[
      #text(size: 38pt, weight: "bold", fill: blue)[→]
    ]
  ][

    #card("But practice is unclear", [
      - real overhead on operating systems
      - effect of hardware and kernel jitter
      - user-space vs kernel implementation
      - difference between measured and predicted costs
      - practical feasibility
    ], fill: red)

  ]

  #v(1em)

  #align(center)[
    #rect(
      width: 88%,
      height: 1.7cm,
      fill: dark-blue,
      radius: 13pt,
    )[
      #align(center + horizon)[
        #text(size: 24pt, weight: "bold", fill: white)[
          Research gap: from theoretical model to measurable system behavior
        ]
      ]
    ]
  ]
]

// ------------------------------------------------------------
// Slide 5 / 7
// Requirement: objectives
// ------------------------------------------------------------

#slide(title: "4. Objectives of the project", outlined: true)[

  #align(center)[
    #text(size: 22pt, weight: "bold", fill: blue)[
      Evaluate whether the non-resumable model is practically viable.
    ]
  ]

  #v(0.8em)

  #cols(columns: (1fr, 1fr, 1fr), gutter: 0.8em)[

    #metric(
      "Implement",
      "Build a prototype that enforces restart-on-preemption semantics.",
      fill: light-blue,
    )

  ][

    #metric(
      "Measure",
      "Quantify preemption latency, restart cost, WCRT, and jitter.",
      fill: yellow,
    )

  ][

    #metric(
      "Compare",
      "Compare real measurements with classical scheduling behavior.",
      fill: green,
    )

  ]

  #v(0.9em)

  #card("Guiding research questions", [
    - Can the model be implemented without excessive overhead?
    - Which platform and implementation strategy is most realistic?
    - Which sources of variability matter most in practice?
    - How far are measured costs from the theoretical model?
  ], fill: pale-blue)
]

// ------------------------------------------------------------
// Slide 6 / 7
// Requirement: project plan
// ------------------------------------------------------------

#slide(title: "5. Project plan", outlined: true)[

  #align(center)[
    #stack(dir: ltr, spacing: 0.12cm)[
      #pill("1. Select platforms")
      #arrow
      #pill("2. Prototype")
      #arrow
      #pill("3. Run workloads")
      #arrow
      #pill("4. Measure")
      #arrow
      #pill("5. Analyze")
    ]
  ]

  #v(0.9em)

  #cols(columns: (1fr, 1fr, 1fr), gutter: 0.75em)[

    #card("Platforms", [
      - embedded RTOS
      - Linux PREEMPT_RT
      - bare-metal reference
      - virtual machines only for exploration
    ])

  ][

    #card("Workloads", [
      - periodic tasks
      - mixed periodic/aperiodic tasks
      - CPU-intensive tasks
      - different interruption points
      - light and heavy load
    ], fill: yellow)

  ][

    #card("Measurements", [
      - ftrace / cyclictest on Linux
      - hardware timers on RTOS
      - GPIO + oscilloscope if needed
      - repeated runs under controlled conditions
    ], fill: green)

  ]

  #v(0.7em)

  #framed[
    Baseline comparison: same workload, same hardware, but classical preemptive or non-preemptive behavior.
  ]
]

// ------------------------------------------------------------
// Slide 7 / 7
// Requirement: presentation constraints + expected contribution
// ------------------------------------------------------------

#slide(title: "6. Expected contribution and deliverables", outlined: true)[

  #cols(columns: (1.2fr, 1fr), gutter: 1em)[

    #card("Expected contribution", [
      #text(weight: "bold")[1. Prototype]  
      A practical implementation of restart-on-preemption.

      #v(0.35em)

      #text(weight: "bold")[2. Measurements]  
      Experimental data on restart overhead, latency, WCRT, and jitter.

      #v(0.35em)

      #text(weight: "bold")[3. Evaluation]  
      A comparison between theoretical expectations and real system behavior.
    ], fill: pale-blue)

  ][

    #card("Presentation requirements", [
      - oral presentation with slides or poster
      - strictly limited to #stress("7 minutes")
      - recommended length: #stress("5 to 7 slides")
      - submit through Université Virtuelle
      - also send a copy to the advisor
    ], fill: yellow)

    #v(0.6em)

    #card("Deadlines", [
      Main session:  
      #stress("22 May 2026, 23h59")

      #v(0.35em)

      August session:  
      #stress("21 August 2026, 23h59")
    ], fill: red)

  ]

  #v(0.9em)

  #align(center)[
    #rect(
      width: 90%,
      height: 1.4cm,
      fill: dark-blue,
      radius: 12pt,
    )[
      #align(center + horizon)[
        #text(size: 22pt, weight: "bold", fill: white)[
          Final question: is the model only theoretically sound, or also usable in practice?
        ]
      ]
    ]
  ]
]