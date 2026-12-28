const Config = {
  serverName: "Midnight Loading Screen",

  backgroundImages: [
    "https://images.unsplash.com/photo-1477959856237-84aced9bfa3e?auto=format&fit=crop&w=1920&q=80",
    "https://images.unsplash.com/photo-1514565131-fce080949d64?auto=format&fit=crop&w=1920&q=80",
  ],
  backgroundInterval: 8000,
  backgroundTransition: 1500,
  loadingMessageInterval: 4500,

  loadingMessages: [
    "Convincing dispatch you're not a cop...",
    "Warming up the city for your arrival...",
    "Bribing traffic lights to stay green...",
    "The loading bar is mostly for dramatic effect",
  ],
  extraDelayMessage: "Getting your character ready. You're almost in.",
  slowLoadDelay: 20000, // ms at 100% before the slow-load notice appears
  slowLoadTitle: "Still working on it",
  slowLoadMessage: "If this is your first time joining, or you've recently cleared your cache, we're preparing the city's resources on your system. This can take up to 5 minutes. Thanks for your patience, it's only this slow the first time.",

  sound: "mp3",
  defaultVolume: 70, // 0–100, starting volume for the music player
  tracks: [
    { file: "track1.mp3", title: "Party House - Kung Pao O'Malley" },
    { file: "track2.mp3", title: "I Feel It All So Deeply - Bail Bonds" },
  ],

  owners: [ // only supports 2 owners; omit image for letter avatars
    {
      name: "Alex Morgan",
      role: "Owner",
    },
    // {
    //   name:  "Sam Rivera",
    //   role:  "Co-Owner",
    //   image: "https://your-cdn.com/owner.png",
    // },
  ],

  staff: [
    {
      name: "Jordan Keefe",
      role: "Community Manager",
    },
    {
      name: "Riley Chen",
      role: "Moderator",
    },
  ],

  showServerVersion: true, // false hides the version banner on the Updates tab
  updateVersion: "1.0.0", // your server version

  rules: [
    {
      title: "Respect the RP",
      text: "Stay in character and give everyone room to play their story.",
    },
    {
      title: "No random violence",
      text: "Don't start trouble without a reason. Conflict should come from roleplay, not boredom.",
    },
  ],

  updates: [
    {
      current: true,
      title: "Housing refresh",
      text: "New interiors and furniture options are live across the city.",
      date: "Jun 2026",
    },
    {
      title: "Economy pass",
      text: "Job payouts and vehicle prices got a balance tune-up.",
      date: "May 2026",
    },
  ],
};
