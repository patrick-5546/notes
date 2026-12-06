# General Interview Preparation

!!! quote ""
    Prepare as much beforehand, as the time between being selected and the interview date could be less than a week

## Before being selected

### Prepare for questions about resume experiences

For each technical experience on your resume, ensure that the source code is easily accessible with documentation and diagrams.
For example, push it to a GitHub repository (making it private if required).
This is helpful when explaining technical details during an interview

Map each resume bullet to a 30-second story.

Next, prepare for common interview questions related to your experiences:

- **Describe a time when you had a conflict when working on a team, and how you resolved it**
    - I have been asked this many, many times
- Tell me about yourself
    - Come up with a couple responses for different types of jobs
- Why are you looking for a new job?
- What motivates you?
- Describe a problem that you solved
- Describe your process for debugging code
- Describe a leadership experience
- Describe a failure, and what you learned from it
- Describe a tough decision, such as a design tradeoff
- Describe a project that you are proud of

Good topics to practice talking about include:

- Collaborating with colleagues to find the best possible solution
    - Receptive to feedback and varying perspectives
    - Each person has different strengths
- Bottom up approach - reusability, test each small part
- Besides performance, consider reliability, sustainable, and reparability

### Prepare for open-ended technical questions

!!! quote ""
    It is more important to be able to clearly explain your ongoing thought process than to solve the problem

[Video on technical interview preparation by Microsoft](https://www.youtube.com/watch?v=8Myx-vy0csM)

Use the STAR method:

Situation

- Listen/read the problem carefully and multiple times
- Describe/write the problem in your own words
- State assumptions
- Don't be afraid to ask clarifying questions

Task

- Describe/write a simple example
- Think about the inputs and outputs

Action

- Demonstrate logical thinking
    - Give initial thoughts, broad overview
    - Subdivide into different parts
- Devise initial solution
- Walkthrough with a simple example to verify correctness
- Think about potential optimizations

Results

- Test final solution
- Ask for feedback, or what they would do, and discuss from there

### Gain interview experience

- Any interview practice is good practice
    - Apply to as many positions as possible
    - Talk with professors about research opportunities
    - Make an appointment with your co-op advisor
    - Ask a friend
- Explain technical experiences so that even people not in the industry can follow
- Practice on-the-spot thinking; connect your answers with relevant experiences

## After being selected

### Interview loop

A typical full-time hardware loop:

1. Recruiter call
2. Hiring-manager call
3. One or more technical screens: about an hour each, on a video call, coding in a shared editor
4. Final round: several technical interviews, a resume deep dive, a behavioral interview,
   and time for [your questions](#prepare-for-position-specific-questions)
    - Sometimes after a take-home assignment
    - Sometimes onsite, with a tour

Some screens are a short call with an engineer, on rapid-fire fundamentals.
In technical interviews, you write RTL, say what it synthesizes to, and draw circuits from code.
Implementation problems take up to an hour each.
They are often loosely specified: see [open-ended technical questions](#prepare-for-open-ended-technical-questions).

### Recruiter and headhunter calls

A recruiter call covers your experience, your interests, and the team.
A headhunter is a recruiter from an outside agency.
They may also know what the interviews cover.

- Prepare [why you're looking](#prepare-for-questions-about-resume-experiences),
  [why the role](#prepare-for-position-specific-questions), and your timeline, such as other interviews in progress
- Ask about the team
- Ask about the interview process: rounds, length, format, topics, and whether you code in RTL or software
- Take notes for the company's [folder](applications.md#keep-a-folder-per-company)

### Study job requisites

Be able to explain them in your own words and relate to your past experiences.

### Make a study plan

!!! quote ""
    Active recall over re-reading

Study in two passes:

1. Essentials: cover every topic's core checklist
2. Depth: go back to the weak areas, for derivations and harder questions

A study day:

1. Read essentials (1 hour)
2. Self-test: cover the answer, and recall it aloud (30 minutes)
3. Build: write code and draw diagrams (2.5 hours)
4. Go deeper on a weak area, or do a timed mock, narrating aloud (1 hour)

While studying:

- Write some code cold, in a blank editor or on paper, without a simulator
- Test the rest by simulating or running it
- Keep worked answers, with clean diagrams in [Mermaid](https://mermaid.js.org/) (state and block diagrams),
  [WaveDrom](https://wavedrom.com/) (waveforms), or [draw.io](https://www.drawio.com/) (gates and datapaths)
- Practice drawing diagrams fast by hand
- Log every miss as a flashcard, and review the oldest first
- Condense the essentials into a one-page cheat sheet

Before the interview:

- Once you know who your interviewers are, research their public work, such as papers and talks
- Test the interview platform, such as [CoderPad's sandbox](https://coderpad.io/sandbox), and your video setup

### Prepare for position-specific questions

- Why do you want to work for the company/team/position?
    - Research reputation, work culture, products/services, etc.
- Prepare questions for your interviewer intended to
    - Help decide if the position is right for you
    - Demonstrate your enthusiasm and passion for the company/position and its products
- Have about five ready, on topics such as:
    - Team structure
    - Collaboration with other teams
    - The design and verification process
    - The toolchain, and how much they trust it
    - How they decide what goes in hardware and what in software
    - How they measure performance
    - Growth and promotion
    - Culture
    - Next steps, and how to prepare for them

#### Position-specific technical questions

Places where you can find past/common interview questions include:

- Past or current employees and interns
- Glassdoor
- Reddit
- LeetCode
- Cracking the Coding Interview
- For hardware roles:
    - [nandland's "Part 2: The Interview"](https://nandland.com/part-2-the-interview/)
    - [thedatabus's guide to high-frequency trading FPGA interviews](https://thedatabus.in/hft_interview/)
    - [getcracked's questions](https://getcracked.io/questions), filtered to Hardware Engineering
    - [HDLBits](https://hdlbits.01xz.net/), for Verilog exercises
- My [Digital Design](../digital_design/index.md) book and [software reference](./software/sw_reference.md) briefly go over the content covered and questions asked in my past interviews
    - They are intended as a way to review and gauge your knowledge rather than to learn new topics

## After the interview

### Analyze results

Immediately after the interview, I like to summarize what happened:

- What were the different sections of the interview, and how much time was spent on each section?
- What technical questions were asked?
- What non-technical questions were asked?

Then I can use this experience to better prepare for future interviews:

- Notes on how the interview went overall
- Research any technical questions that I was unsure of
- Prepare for any non-technical questions that I could answer better

### Ask for feedback

Ask the recruiter for feedback, and practice what it names.
