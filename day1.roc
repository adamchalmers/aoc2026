app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.29.0/9WyaGWRAjfxQYBS6Q1BkXR3F1mauDvLUzQDaQmLVAWWC.tar.zst" }
import pf.Path
import pf.OsStr
import pf.Stdout

# Try({}, _) has Ok branch of {}, i.e. a record with no fields (unit type?)
# and an inferred error type.
main! : List(OsStr) => Try({}, _)
main! = |_args| {
	# Read data
	in_file : Path
	in_file = "inputs/q1_input.txt"
	contents = in_file.read_utf8!()?

	# Parse and solve
	parsed = parse(contents)?
	q1_answer = q1(parsed).to_str()
	Stdout.line!("Q1: ${q1_answer}")?
	q2_answer = q2(parsed).to_str()
	Stdout.line!("Q2: ${q2_answer}")
}

Id : U32

Frequency : U32

parse : Str -> Try(List(Id), _)
parse = |input_string| {
	input_string.split_on("\n").map_try(Id.from_str)
}

q1 : List(Id) -> Id
q1 = |parsed| {
	parsed |> frequencies |> most_common(3, True)
		|> List.fold(
			1,
			|a, b| a * b,
		)
}

q2 : List(Id) -> Id
q2 = |parsed| {
	parsed |> frequencies |> most_common(3, False)
		|> List.fold(
			1,
			|a, b| a * b,
		)
}

frequencies : List(Id) -> Dict(Id, Frequency)
frequencies = |ids| {
	update = |id| {
		match id {
			Err(Missing) => Ok(1)
			Ok(freq) => Ok(freq + 1)
		}
	}
	ids.fold(Dict.with_capacity(ids.len()), |freqs, id| freqs.update(id, update))
}

## Returns the IDs from this list, sorted by frequency (most frequent to least)
most_common : Dict(Id, Frequency), U64, Bool -> List(Id)
most_common = |freqs, n, rev| {
	items = freqs.to_list().sort_by(|(_k, v)| v).map(|(k, _v)| k)
	if rev {
		items.rev().take_first(n)
	} else {
		items.take_first(n)
	}
}

expect
	q1(parse(test_data)?) == 186276

expect
	q2(parse(test_data)?) == 193050

test_data =
	\\57
	\\57
	\\55
	\\57
	\\76
	\\78
	\\57
	\\45
	\\43
	\\78
	\\43
	\\76
	\\43
	\\78
	\\57
	\\45
	\\57
	\\76
	\\43
	\\43
	\\76
