app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.29.0/9WyaGWRAjfxQYBS6Q1BkXR3F1mauDvLUzQDaQmLVAWWC.tar.zst" }
import pf.Path
import pf.OsStr
import pf.Stdout

# Try({}, _) has Ok branch of {}, i.e. a record with no fields (unit type?)
# and an inferred error type.
main! : List(OsStr) => Try({}, _)
main! = |_args| {
	in_file : Path
	in_file = "inputs/q1_input.txt"
	contents = in_file.read_utf8!()?
	q1_answer = q1(contents)?.to_str()
	Stdout.line!("Q1: ${q1_answer}")?
	# text = "hello"

	# Stdout.line!("${text}")?
	Ok({})
}

Id : U32

Frequency : U32

q1 : Str -> Try(Id, _)
q1 = |input_string| {
	maybe_parsed = input_string.split_on("\n").map_try(Id.from_str)
	match maybe_parsed {
		Ok(parsed) => Ok(
			parsed |> frequencies |> most_common(3)
				|> List.fold(
					1,
					|a, b| a * b,
				),
		)
		Err(e) => Err(e)
	}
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
most_common : Dict(Id, Frequency), U64 -> List(Id)
most_common = |freqs, n| {
	freqs.to_list().sort_by(|(_k, v)| v).map(|(k, _v)| k).rev().take_first(n)
}

expect
	q1(test_data) == Ok(186276)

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
