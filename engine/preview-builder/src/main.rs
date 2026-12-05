use std::fs;
use std::io::{self, Write};
use std::path::Path;
use std::process::{Command, ExitCode};

const SOURCES: [(&str, &str, &str); 2] = [
    ("Develop", "Development", "develop/games"),
    ("Release", "Release", "games"),
];

fn is_preview(name: &str) -> bool {
    name.to_ascii_lowercase()
        .rsplit_once("-preview-v")
        .is_some_and(|(_, version)| {
            !version.is_empty() && version.bytes().all(|byte| byte.is_ascii_digit())
        })
}

fn game_modules(directory: &Path) -> io::Result<Vec<String>> {
    let entries = match fs::read_dir(directory) {
        Ok(entries) => entries,
        Err(error) if error.kind() == io::ErrorKind::NotFound => return Ok(Vec::new()),
        Err(error) => return Err(error),
    };

    let mut games = Vec::new();
    for entry in entries {
        let entry = entry?;
        let path = entry.path();
        if !entry.file_type()?.is_file()
            || !path
                .extension()
                .and_then(|ext| ext.to_str())
                .is_some_and(|ext| ext.eq_ignore_ascii_case("lua"))
        {
            continue;
        }

        if let Some(name) = path.file_stem().and_then(|stem| stem.to_str()) {
            let mut bytes = name.bytes();
            let valid_start = bytes
                .next()
                .is_some_and(|byte| byte.is_ascii_alphanumeric() || byte == b'_');
            if valid_start
                && bytes.all(|byte| byte.is_ascii_alphanumeric() || matches!(byte, b'_' | b'-'))
                && !is_preview(name)
            {
                games.push(name.to_owned());
            }
        }
    }
    games.sort_unstable();
    Ok(games)
}

fn select(prompt: &str, count: usize) -> io::Result<Option<usize>> {
    let mut input = String::new();
    loop {
        print!("{prompt}: ");
        io::stdout().flush()?;
        input.clear();
        if io::stdin().read_line(&mut input)? == 0 || input.trim().eq_ignore_ascii_case("q") {
            return Ok(None);
        }
        if let Ok(number) = input.trim().parse::<usize>() {
            if (1..=count).contains(&number) {
                return Ok(Some(number - 1));
            }
        }
        eprintln!("Enter a number from 1 to {count}, or Q to quit.");
    }
}

fn run() -> Result<(), Box<dyn std::error::Error>> {
    let repo = Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .and_then(Path::parent)
        .ok_or("Could not locate the stacked repository.")?;

    println!("stacked preview builder");
    let (source, games) = loop {
        for (index, (_, label, directory)) in SOURCES.iter().enumerate() {
            println!("  {}. {label} ({directory}/)", index + 1);
        }
        println!("  Q. Quit");
        let Some(index) = select("Select a source", SOURCES.len())? else {
            return Ok(());
        };
        let (source, _, directory) = SOURCES[index];
        let games = game_modules(&repo.join(directory))?;
        if !games.is_empty() {
            break (source, games);
        }
        println!("No buildable Lua modules in {directory}/.\n");
    };

    for (index, name) in games.iter().enumerate() {
        println!("  {}. {name}", index + 1);
    }
    println!("  Q. Quit");
    let Some(index) = select("Select a game", games.len())? else {
        return Ok(());
    };
    let game = &games[index];

    let status = Command::new("powershell")
        .current_dir(repo)
        .args(["-NoProfile", "-ExecutionPolicy", "Bypass", "-File"])
        .arg(repo.join("build-dev.ps1"))
        .args(["-Source", source, "-Game", game.as_str()])
        .status()?;
    if !status.success() {
        return Err(format!("The preview build for {game} failed ({status}).").into());
    }
    Ok(())
}

fn main() -> ExitCode {
    match run() {
        Ok(()) => ExitCode::SUCCESS,
        Err(error) => {
            eprintln!("stacked: {error}");
            ExitCode::FAILURE
        }
    }
}
