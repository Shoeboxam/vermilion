//! Identifier-only native specification bindings. This is data, never Lean source.
use std::collections::BTreeSet;

#[derive(Clone, Debug, serde::Deserialize)]
#[serde(deny_unknown_fields)]
pub struct BindingEntry {
    pub rust: String,
    pub module: String,
    pub lean: String,
}

#[derive(Clone, Debug, Default, serde::Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Bindings {
    #[serde(default)]
    pub types: Vec<BindingEntry>,
    #[serde(default)]
    pub functions: Vec<BindingEntry>,
}

pub fn lean_name(name: &str) -> bool {
    !name.is_empty() && name.split('.').all(|segment| {
        let mut cs = segment.chars();
        matches!(cs.next(), Some(c) if c.is_ascii_alphabetic() || c == '_')
            && cs.all(|c| c.is_ascii_alphanumeric() || c == '_' || c == '\'')
            && !["_root_", "by", "def", "axiom", "example", "theorem", "end", "namespace", "where", "let", "fun", "match", "if", "then", "else", "in", "do", "import", "open", "instance", "class", "structure", "inductive"].contains(&segment)
    })
}

pub fn fingerprint(text: &str) -> String {
    let mut hash: u64 = 0xcbf29ce484222325;
    for byte in text.as_bytes() { hash ^= u64::from(*byte); hash = hash.wrapping_mul(0x100000001b3); }
    format!("{hash:016x}")
}

impl Bindings {
    pub fn parse(text: &str) -> Result<Self, String> {
        let bindings: Self = serde_json::from_str(text).map_err(|e| format!("invalid native bindings: {e}"))?;
        if bindings.types.is_empty() && bindings.functions.is_empty() {
            return Err("native bindings must not be empty".into());
        }
        let mut seen = BTreeSet::new();
        for entry in bindings.types.iter().chain(&bindings.functions) {
            if !seen.insert(&entry.rust) { return Err(format!("duplicate native mapping for {}", entry.rust)); }
            if !entry.rust.split("::").all(|s| !s.is_empty() && s.chars().all(|c| c.is_ascii_alphanumeric() || c == '_')) || !entry.rust.contains("::") {
                return Err(format!("invalid canonical Rust path {}", entry.rust));
            }
            if !lean_name(&entry.module) || !lean_name(&entry.lean) || entry.module.starts_with("generated.") || entry.module == "generated" {
                return Err(format!("invalid native module/constant for {}", entry.rust));
            }
        }
        Ok(bindings)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test] fn rejects_malformed_and_conflicting_bindings() {
        for text in [r#"{}"#, r#"{"unknown":[]}"#, r#"{"functions":[{"rust":"x::f","module":"Mathlib;bad","lean":"Real.log"}]}"#, r#"{"types":[{"rust":"x::T","module":"Mathlib","lean":"EReal"},{"rust":"x::T","module":"Mathlib","lean":"Real"}]}"#] {
            assert!(Bindings::parse(text).is_err(), "accepted {text}");
        }
        assert!(Bindings::parse(r#"{"functions":[{"rust":"x::ln","module":"Mathlib.Analysis.SpecialFunctions.Log.Basic","lean":"Real.log"}]}"#).is_ok());
    }
}
