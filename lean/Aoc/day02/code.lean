namespace Day02

structure RangeIDS : Type where
  min : Nat
  max : Nat
  deriving Repr, BEq

def splitID (id : String) : Option (String × String) := do
  if id.isEmpty then
    none
  else
    let size := id.length
    let firstPart := id.take (size/2)
    let secondPart := id.drop (size/2)
    pure (firstPart, secondPart)

def simpleSequenceIsValid (id : Nat) : Bool :=
  let strID := toString id
  match splitID strID with
  | some (r, l) => r == l
  | none => false

def listBetween (ids : RangeIDS) : List Nat :=
  let size : Nat := (ids.max - ids.min) + 1
  (List.range size).map (fun i => ids.min + i)

def filter1 (ids : List Nat) : List Nat :=
  ids.filter (fun x => simpleSequenceIsValid x)

def sumElems (listElems : List Nat) : Nat :=
  listElems.sum

def response1 (input : List RangeIDS) : IO Unit := do
  let listElem := input.map listBetween
  let invalidList := listElem.map filter1
  let total := invalidList.map sumElems
  IO.println s!"Response: {total.sum}"

def divID (r l division : Nat) (count : Nat) : Bool :=
  match count with
  | 0 => r == 0
  | 1 => r == l
  | count + 1 =>
      let newL := r % (10 ^ division)
      let newR := r / (10 ^ division)
      if newL == l then
        divID newR l division count
      else
        false
termination_by
  count

def mutipleSplitID (id : Nat) (idLen : Nat) (division : Nat) : Bool :=
  match division with
  | 0 => false
  | division + 1 =>
    let blockLen := division + 1
    if idLen % blockLen == 0 ∧
       divID
         id
         (id % (10 ^ blockLen))
         blockLen
         (idLen / blockLen)
    then
      true
    else
      mutipleSplitID id idLen division
termination_by
  division

def mutipleSequenceIsValid (id : Nat) : Bool :=
  let idLen := (toString id).length
  mutipleSplitID id idLen (idLen / 2)

def filter2 (ids : List Nat) : List Nat :=
  ids.filter (fun x => mutipleSequenceIsValid x)

def response2 (input : List RangeIDS) : IO Unit := do
  let listElem := input.map listBetween
  let invalidList := listElem.map filter2
  let total := invalidList.map sumElems
  IO.println s!"Response: {total.sum}"

def takeTwo (xs : List α) : Option (α × α) :=
  match xs with
  | a :: b :: _ => some (a, b)
  | _ => none

def parseID (ids : String) : Option RangeIDS := do
  let (a, b) ← takeTwo (ids.splitOn "-")
  let x ← a.toNat?
  let y ← b.toNat?
  pure {min := x, max := y}

def readInput (input : String) : IO (List RangeIDS) := do
  let content ← IO.FS.readFile input
  let items := content.splitOn ","
  return items.filterMap parseID

def main : IO Unit := do
  let testInput <- readInput "Aoc/day02/test.txt"
  let input <- readInput "Aoc/day02/input.txt"
  response1 testInput;
  response1 input;
  response2 testInput;
  response2 input;

end Day02
